{ pkgs, lib, inputs, ... }:

let
  # ~/.zen only: nixpkgs forces MOZ_LEGACY_PROFILES=1; update if the profile resets.
  zenProfile = ".zen/jh5e32x2.Default Profile";

  # wabi owns the CSS side of the theme and the user.js prefs.
  zenWabi = pkgs.fetchFromGitHub {
    owner = "parazeeknova";
    repo = "zen-wabi";
    rev = "4b42ce351504f95de53aaf57d6bf70df85e0dd53";
    hash = "sha256-RmZ0WX4WzQ/TK/fbIog8p7r+kGuHe1x1heSZpBd6rI4=";
  };

  # zen-wabi commits its Matugen userscript as symlinks into the author's
  # dotfiles checkout, so they dangle in the tarball. The real files live in
  # that dotfiles repo; pin it instead of shipping broken links.
  doty = pkgs.fetchFromGitHub {
    owner = "parazeeknova";
    repo = "doty";
    rev = "e5827341d27a58ccbb892bc9984a7b04285d4358";
    hash = "sha256-ww1+QROUVf7ZgaFuDLC1Pf23Xmdkt+w/IQWM5Frs0F0=";
  };
  dotyZen = "${doty}/modules/features/applications/zen/fx-autoconfig";

  # config.js loads userscripts from chrome/utils (via chrome.manifest) and
  # watches chrome/JS for *.uc.js.
  fxAutoconfig = pkgs.fetchFromGitHub {
    owner = "MrOtherGuy";
    repo = "fx-autoconfig";
    rev = "dfdab5684faffc112b76ccb1d8cab7f75da0102c";
    hash = "sha256-bpOt/fD8zZiKbb2sRQHl7eobuGklY9c2QI/jmYi9WE4=";
  };

  # Layout the browser and matugen-bridge.uc.js expect. wabi ships matugen
  # placeholders ({{accent}} …) that only the upstream matugen run fills in; left
  # literal they make every var(--matugen-*) invalid, which is why selection
  # painted transparent. Seed them with Catppuccin Mocha first-paint values —
  # the bridge overwrites them at runtime — then apply two surgical deviations:
  #   * wabi hardcodes `border-radius: 0 !important` on ~15 chrome selectors to
  #     force MD3E squares. Dropping just those declarations lets Zen's own
  #     rounding apply without touching any other rule.
  #   * the menu panels are exempt from that: Zen rounds --panel-border-radius
  #     while wabi's inner menu content stays square, so panels paint past their
  #     own edge. Those are restored at the end of the sheet.
  zenChrome = pkgs.runCommand "zen-wabi-chrome" { } ''
    mkdir -p $out/JS/Matugen
    cp -r ${zenWabi}/fx-autoconfig/profile/chrome/utils $out/utils
    cp ${zenWabi}/userChrome.css.template $out/userChrome.css
    cp ${zenWabi}/userContent.css.template $out/userContent.css
    cp ${zenWabi}/userContent.css.template $out/matugen-userstyles.css
    cp ${zenWabi}/userContent.github.template $out/matugen-userstyles-github.css
    cp ${zenWabi}/user.js.template $out/user.js
    cp ${dotyZen}/profile/chrome/JS/matugen-bridge.uc.js $out/JS/matugen-bridge.uc.js
    cp ${dotyZen}/profile/chrome/JS/Matugen/MatugenParent.sys.mjs $out/JS/Matugen/MatugenParent.sys.mjs
    cp ${dotyZen}/profile/chrome/JS/Matugen/MatugenChild.sys.mjs $out/JS/Matugen/MatugenChild.sys.mjs

    # Store copies are read-only; the patched sheets must be writable.
    chmod u+w $out/userChrome.css $out/userContent.css \
      $out/matugen-userstyles.css $out/matugen-userstyles-github.css

    for sheet in $out/userChrome.css $out/userContent.css \
      $out/matugen-userstyles.css $out/matugen-userstyles-github.css; do
      sed -i \
        -e 's/{{bg_dark}}/#181825/g' \
        -e 's/{{bg_light}}/#313244/g' \
        -e 's/{{bg}}/#1e1e2e/g' \
        -e 's/{{fg_light}}/#f5e0dc/g' \
        -e 's/{{fg}}/#cdd6f4/g' \
        -e 's/{{accent}}/#cba6f7/g' \
        -e 's/{{secondary}}/#89b4fa/g' \
        -e 's/{{tertiary}}/#f5c2e7/g' \
        -e 's/(--panel-)?border-radius:[[:space:]]*0(px)?[[:space:]]*!important;//g' \
        "$sheet"
    done

    cat >> $out/userChrome.css <<'EOF'

    /* Menus stay square so their content cannot paint past the panel edge. */
    menupopup,
    panel,
    menu,
    menuitem,
    menucaption {
      border-radius: 0 !important;
    }

    menupopup,
    panel,
    #PlacesToolbar menupopup,
    .tab-context-menu {
      --panel-border-radius: 0 !important;
    }
    EOF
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
  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;
    package = patchedZen;
    profiles.default.isDefault = true;
  };

  # Profiles are mutable and multiply over time, so the theme is linked in at
  # activation time instead of being owned by home.file.
  home.activation.zenWabi = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    for profile in "$HOME/${zenProfile}" "$HOME"/.zen/*/; do
      profile="''${profile%/}"

      # The declared profile is seeded even before Zen first starts; any other
      # directory only counts when it holds a real profile.
      if [ "$profile" != "$HOME/${zenProfile}" ]; then
        [ -f "$profile/prefs.js" ] || [ -f "$profile/times.json" ] || continue
      fi

      chrome_dir="$profile/chrome"
      run mkdir -p "$chrome_dir/JS/Matugen"

      run ln -sfn "${zenChrome}/user.js" "$profile/user.js"
      run ln -sfn "${zenChrome}/userChrome.css" "$chrome_dir/userChrome.css"
      run ln -sfn "${zenChrome}/userContent.css" "$chrome_dir/userContent.css"
      run ln -sfn "${zenChrome}/matugen-userstyles.css" "$chrome_dir/matugen-userstyles.css"
      run ln -sfn "${zenChrome}/matugen-userstyles-github.css" "$chrome_dir/matugen-userstyles-github.css"
      run ln -sfn "${zenChrome}/JS/matugen-bridge.uc.js" "$chrome_dir/JS/matugen-bridge.uc.js"
      run ln -sfn "${zenChrome}/JS/Matugen/MatugenParent.sys.mjs" "$chrome_dir/JS/Matugen/MatugenParent.sys.mjs"
      run ln -sfn "${zenChrome}/JS/Matugen/MatugenChild.sys.mjs" "$chrome_dir/JS/Matugen/MatugenChild.sys.mjs"

      # autoRegister needs the manifest at chrome/utils/chrome.manifest.
      run rm -rf "$chrome_dir/utils"
      run ln -sfn "${zenChrome}/utils" "$chrome_dir/utils"
    done
  '';
}
