{ ... }:
{
  flake.aspects.zen.homeManager = { config, lib, pkgs, inputs, ... }:

    let
      # fx-autoconfig is only a loader here: config.js (installed as mozilla.cfg
      # next to the binary) bootstraps chrome/utils, which loads every
      # chrome/JS/*.uc.js.
      fxAutoconfig = pkgs.fetchFromGitHub {
        owner = "MrOtherGuy";
        repo = "fx-autoconfig";
        rev = "dfdab5684faffc112b76ccb1d8cab7f75da0102c";
        hash = "sha256-bpOt/fD8zZiKbb2sRQHl7eobuGklY9c2QI/jmYi9WE4=";
      };

      # Zen tints pages itself: a Boost carries HSL knobs (dotAngleDeg/saturation/
      # brightness) that its own colour-boost engine applies per domain. This script
      # only keeps those knobs in sync with Matugen's primary — no CSS, no actors.
      # Source lives in config/zen/matugen-boosts.uc.js so it stays real JavaScript;
      # the XDG paths it needs are substituted in, keeping them sourced from config.
      matugenBoosts = pkgs.writeText "matugen-boosts.uc.js" (
        builtins.replaceStrings
          [ "@configHome@" "@cacheHome@" ]
          [ config.xdg.configHome config.xdg.cacheHome ]
          (builtins.readFile ../../config/zen/matugen-boosts.uc.js)
      );

      # Zen parses its chrome sheet only at startup, so nudge the matugen-boosts
      # bridge (which owns this socket) to re-read the palette. No socket means Zen
      # is not running: stay a silent no-op, never fail Matugen.
      reloadPalette = pkgs.writeShellApplication {
        name = "matugen-zen";
        runtimeInputs = [ pkgs.netcat ];
        text = ''
          sock="${config.xdg.cacheHome}/matugen-boosts-zen.sock"
          [ -S "$sock" ] || exit 0
          printf x | nc -U "$sock" >/dev/null 2>&1 || true
        '';
      };

      # Zen theming entrypoint. The colours live in
      # ${config.xdg.configHome}/dms/zen.css, which DMS regenerates with Matugen on
      # every wallpaper/theme change; this file only imports it, so no colour is
      # ever duplicated here. The path is derived, never hardcoded.
      userChrome = pkgs.writeText "zen-userChrome.css" ''
        /* DMS/Matugen-generated stylesheet. */
        @import url("file://${config.xdg.configHome}/dms/zen.css");
      '';

      # userChrome.css never reaches web content, so this sheet imports the same DMS
      # colours for pages: the new-tab background and a selection highlight that
      # matches the wallpaper instead of the stock blue.
      userContent = pkgs.writeText "zen-userContent.css" ''
        @import url("file://${config.xdg.configHome}/dms/zen.css");

        @-moz-document url-prefix("about:newtab"), url-prefix("about:blank"), url-prefix("about:home") {
          html,
          body {
            background-color: var(--zen-main-browser-background, #1e1e2e) !important;
          }
        }

        ::selection,
        ::-moz-selection {
          background-color: var(--zen-primary-color, #cba6f7) !important;
          /* Darker wallpapers give a dark primary, lighter ones a light primary;
             contrast-color() picks readable text for either. The fallback keeps
             the selection legible if the function is unavailable. */
          color: var(--zen-main-browser-background, #1e1e2e) !important;
          color: contrast-color(var(--zen-primary-color, #cba6f7)) !important;
          text-shadow: none !important;
        }
      '';

      userJs = pkgs.writeText "zen-user.js" ''
        user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
      '';

      # Autoconfig only reads mozilla.cfg from the install directory, and the
      # zen-browser wrapper keeps the real binary in lib/. Copy the package so the
      # cfg and its pref file can sit next to that binary, then retarget the
      # wrapper and restore the lib/ path for XPCOM.
      patchedZen = pkgs.stdenv.mkDerivation {
        name = "zen-browser-autoconfig";
        src = inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.twilight;
        nativeBuildInputs = [ pkgs.copyDesktopItems ];

        buildCommand = ''
          mkdir -p $out
          cp -rL $src/* $out/
          chmod -R u+w $out

          LIB_DIR=$(echo $out/lib/zen-bin-*)
          cp ${fxAutoconfig}/program/config.js $LIB_DIR/mozilla.cfg
          mkdir -p $LIB_DIR/defaults/pref
          cat > $LIB_DIR/defaults/pref/config-prefs.js <<'EOF'
          pref("general.config.obscure_value", 0);
          pref("general.config.filename", "mozilla.cfg");
          pref("general.config.sandbox_enabled", false);
          EOF

          sed -i "s|$src|$out|g" $out/bin/zen-twilight
          ZEN_BIN_DIR=$(basename $out/lib/zen-bin-*)
          rm -f $out/bin/.zen-twilight-wrapped
          ln -s ../lib/$ZEN_BIN_DIR/zen $out/bin/.zen-twilight-wrapped
        '';
      } // {
        # The HM module may ask for overrides; keep the patched package.
        override = lib.setFunctionArgs (_: patchedZen) { cfg = true; };
      };
    in
    {
      imports = [ inputs.zen-browser.homeModules.twilight ];

      programs.zen-browser = {
        enable = true;
        setAsDefaultBrowser = true;
        package = patchedZen;
        profiles.default.isDefault = true;
      };

      # Zen names every profile directory per install ("<salt>.Default Profile") and
      # records it in ~/.zen/profiles.ini, so the path only exists at runtime — it
      # is discovered here, never declared here. profiles.ini is Zen-owned and only
      # read; a directory holding prefs.js counts even when it is not listed.
      home.activation.zenProfiles = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        zen_root="$HOME/.zen"
        dirs=()
        seen=" "

        add() {
          case "$seen" in
            *" $1 "*) ;;
            *)
              seen="$seen$1 "
              dirs+=("$1")
              ;;
          esac
        }

        if [ -f "$zen_root/profiles.ini" ]; then
          while IFS= read -r line; do
            case "$line" in
              Path=*)
                path="''${line#Path=}"
                case "$path" in
                  "") ;;
                  /*) add "$path" ;;
                  *) add "$zen_root/$path" ;;
                esac
                ;;
            esac
          done < "$zen_root/profiles.ini"
        fi

        # Profiles Zen kept around without (or before) registering them.
        for dir in "$zen_root"/*/; do
          if [ -f "$dir/prefs.js" ] || [ -f "$dir/times.json" ]; then
            add "''${dir%/}"
          fi
        done

        if [ ''${#dirs[@]} -eq 0 ]; then
          echo "zenProfiles: no profile yet, theming is linked on the next switch" >&2
        fi

        for profile in ''${dirs[@]+"''${dirs[@]}"}; do
          run mkdir -p "$profile/chrome/JS"
          run ln -sfn "${userChrome}" "$profile/chrome/userChrome.css"
          run ln -sfn "${userContent}" "$profile/chrome/userContent.css"
          run ln -sfn "${matugenBoosts}" "$profile/chrome/JS/matugen-boosts.uc.js"
          run ln -sfn "${userJs}" "$profile/user.js"

          # Leftovers from the zen-wabi/fx-autoconfig experiment: they would be
          # loaded next to matugen-boosts.uc.js and fight it over the same boosts.
          run rm -rf "$profile/chrome/JS/Matugen"
          run rm -f "$profile/chrome/JS/matugen-bridge.uc.js"

          # fx-autoconfig's bootstrap: config.js registers chrome/utils/chrome.manifest,
          # which is what makes chrome/JS/*.uc.js load.
          run rm -rf "$profile/chrome/utils"
          run ln -sfn "${fxAutoconfig}/profile/chrome/utils" "$profile/chrome/utils"
        done
      '';

      # Restarting DMS re-runs its Matugen pass, which rewrites dms/zen.css, so the
      # new palette is on screen right after `nh os switch`. A missing unit (first
      # install, no user session) must not fail the activation.
      home.activation.reloadMatugen = lib.hm.dag.entryAfter [ "zenProfiles" ] ''
        run systemctl --user restart dms.service || true
      '';

      # Runs first: the palette is re-read even if cursor matching fails afterwards.
      theming.matugen.hooks = [ { order = 10; package = reloadPalette; } ];
    };
}
