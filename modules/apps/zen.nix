{ inputs, ... }:
{
  den.aspects.zen.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:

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
      # Source is inline below so it stays real JavaScript; the XDG paths it
      # needs are substituted in.
      matugenBoosts = pkgs.writeText "matugen-boosts.uc.js" (
        builtins.replaceStrings
          [ "@configHome@" "@cacheHome@" ]
          [ config.xdg.configHome config.xdg.cacheHome ]
          (''
            // Matugen -> Zen Boosts. Loaded by fx-autoconfig from chrome/JS.
            (() => {
              "use strict";

              // Services is a chrome-context global; importing it as a module aborts
              // the script.
              const LOG = "[matugen-boosts]";
              const COLORS = "@configHome@/colors.json";
              const ZEN_CSS = "@configHome@/dms/zen.css";
              const LOGFILE = "@cacheHome@/matugen-boosts.log";
              const SOCK = "@cacheHome@/matugen-boosts-zen.sock";
              // Only used when the socket cannot be bound; the normal path is the event.
              const POLL_MS = 2000;

              // Loading is silent by design (browser console is not user-visible), so a
              // tiny rolling log is the only way to tell "script never ran" from
              // "script ran and failed".
              const buf = [];
              function log(msg) {
                buf.push(new Date().toISOString() + " " + msg);
                if (buf.length > 200) buf.shift();
                try {
                  IOUtils.writeUTF8(LOGFILE, buf.join("\n") + "\n");
                } catch (e) {}
              }

              log("script loaded");

              let manager = null;
              let accent = null;
              let light = false;
              let loaded = false;

              // domain -> accent it was last tinted with
              const applied = new Map();

              function clamp01(v) {
                return Math.max(0, Math.min(1, v));
              }

              function hexToHsl(hex) {
                const m = /^#?([0-9a-f]{6})$/i.exec(String(hex || "").trim());
                if (!m) return null;
                const n = parseInt(m[1], 16);
                const r = ((n >> 16) & 255) / 255;
                const g = ((n >> 8) & 255) / 255;
                const b = (n & 255) / 255;
                const max = Math.max(r, g, b);
                const min = Math.min(r, g, b);
                const l = (max + min) / 2;
                const d = max - min;
                if (d === 0) return [0, 0, l];
                const s = d / (1 - Math.abs(2 * l - 1));
                let h;
                if (max === r) h = ((g - b) / d) % 6;
                else if (max === g) h = (b - r) / d + 2;
                else h = (r - g) / d + 4;
                return [(h * 60 + 360) % 360, s, l];
              }

              // Zen's ZenBoostsChild reads these as HSL: angle = hue, and saturation /
              // brightness are inverted because they describe the tint's distance from
              // the page, not the colour itself.
              function knobs() {
                const hsl = hexToHsl(accent);
                if (!hsl) return null;
                const h = hsl[0];
                const s = hsl[1];
                const l = hsl[2];
                return {
                  boostName: "matugen",
                  autoTheme: false,
                  enableColorBoost: true,
                  smartInvert: false,
                  contrast: 0.75,
                  dotAngleDeg: h,
                  dotPos: { x: 0.76, y: 0.66 },
                  dotDistance: 0.91,
                  secondaryDotAngleDegDelta: light ? 0 : 55,
                  secondaryDotPos: { x: 0.5, y: 0.81 },
                  saturation: 1 - s,
                  brightness: clamp01((l - 0.1) / 0.9),
                  changeWasMade: true,
                };
              }

              function activeBoost(domain) {
                let boost = manager.loadActiveBoostFromStore(domain);
                if (boost) return boost;
                const all = manager.loadBoostsFromStore(domain);
                if (all && all.length) {
                  manager.makeBoostActiveForDomain(domain, all[0].id);
                } else {
                  const created = manager.createNewBoost(domain);
                  if (!created) return null;
                  manager.makeBoostActiveForDomain(domain, created.id);
                }
                return manager.loadActiveBoostFromStore(domain);
              }

              function tintDomain(domain) {
                const boost = activeBoost(domain);
                if (!boost) return;
                const data = boost.boostEntry.boostData;
                // Clear customCSS.
                data.customCSS = "";
                Object.assign(data, knobs());
                // saveBoostToStore = updateBoost + writeToDisk, so the tint survives a
                // restart; updateBoost alone only touches memory.
                manager.saveBoostToStore(boost);
                applied.set(domain, accent);
                log("tinted " + domain + " with " + accent);
              }

              function hostOf(tab) {
                try {
                  const uri = tab.linkedBrowser && tab.linkedBrowser.currentURI;
                  if (!uri || !uri.host) return null;
                  if (!uri.schemeIs("http") && !uri.schemeIs("https")) return null;
                  return uri.host;
                } catch (e) {
                  return null;
                }
              }

              function watch(win) {
                if (!win.gBrowser || win.__matugenBoosts) return;
                win.__matugenBoosts = true;
                for (const type of ["TabSelect", "TabOpen"]) {
                  win.addEventListener(type, () => sweep(), true);
                }
              }

              function sweep() {
                if (!manager || !accent || !loaded) return;
                const wins = Services.wm.getEnumerator("navigator:browser");
                while (wins.hasMoreElements()) {
                  const win = wins.getNext();
                  if (!win.gBrowser) continue;
                  watch(win);
                  for (const tab of win.gBrowser.tabs) {
                    const host = hostOf(tab);
                    if (!host || applied.get(host) === accent) continue;
                    try {
                      tintDomain(host);
                    } catch (e) {
                      log("tint " + host + " failed: " + e.message);
                      console.error(LOG, "tint " + host + ": " + e.message);
                    }
                  }
                }
              }

              // A chrome sheet's @import is parsed once at startup, so a Matugen run
              // would retint the boosts but leave the browser UI (sidebar, toolbars)
              // stale until a restart. Re-parsing the imported sheet with the file's
              // current text repaints every open chrome window in place.
              let cssText = null;
              let cssBroken = false;

              function collectSheets(sheet, href, out) {
                try {
                  if (sheet.href === href) out.push(sheet);
                  for (const rule of sheet.cssRules || []) {
                    if (rule.styleSheet) collectSheets(rule.styleSheet, href, out);
                  }
                } catch (e) {}
                return out;
              }

              async function readText(path) {
                if (typeof IOUtils !== "undefined" && IOUtils.readUTF8) {
                  return IOUtils.readUTF8(path);
                }
                const mod = await ChromeUtils.importESModule(
                  "resource://gre/modules/IOUtils.sys.mjs",
                );
                return mod.IOUtils.readUTF8(path);
              }

              async function syncChromeCSS() {
                let text;
                try {
                  text = await readText(ZEN_CSS);
                } catch (e) {
                  if (!cssBroken) {
                    cssBroken = true;
                    log("zen.css read failed: " + e.message);
                  }
                  return;
                }
                if (typeof text !== "string" || !text || text === cssText) return;
                cssText = text;
                const href = Services.io.newURI("file://" + ZEN_CSS).spec;
                let n = 0;
                const wins = Services.wm.getEnumerator(null);
                while (wins.hasMoreElements()) {
                  const win = wins.getNext();
                  try {
                    const sheets = win.InspectorUtils.getAllStyleSheets(
                      win.document,
                      false,
                    );
                    for (const sheet of sheets.flatMap((s) =>
                      collectSheets(s, href, []),
                    )) {
                      win.InspectorUtils.parseStyleSheet(sheet, text);
                      n++;
                    }
                  } catch (e) {}
                }
                if (n) log("chrome css reloaded (" + n + ", " + text.length + "b)");
              }

              async function readJSON(path) {
                if (typeof IOUtils !== "undefined" && IOUtils.readJSON) {
                  return IOUtils.readJSON(path);
                }
                const mod = await ChromeUtils.importESModule(
                  "resource://gre/modules/IOUtils.sys.mjs",
                );
                return mod.IOUtils.readJSON(path);
              }

              async function refresh() {
                let json;
                try {
                  json = await readJSON(COLORS);
                } catch (e) {
                  log("read colors failed: " + e.message);
                  return;
                }
                const next = json && json.colors && json.colors.color13;
                if (!next || next === accent) return;
                accent = next;
                light = json.mode === "light";
                log("accent " + accent + " (" + (light ? "light" : "dark") + ")");
                sweep();
              }

              // Matugen cannot reach a running browser on its own, so the cursor hook
              // connects to this unix socket after every run. It is the only event
              // source that needs no polling, no extension and no debug port, and the
              // hook's `-S` test makes it a no-op while Zen is closed.
              let server = null;
              let syncing = false;

              function syncAll() {
                if (syncing) return;
                syncing = true;
                (async () => {
                  try {
                    await refresh();
                    await syncChromeCSS();
                    sweep();
                  } catch (e) {
                    log("sync failed: " + e.message);
                  } finally {
                    syncing = false;
                  }
                })();
              }

              async function listen() {
                try {
                  // initWithFilename fails with ADDRESS_IN_USE when anything (a socket
                  // left by a crash) already sits at the path.
                  await IOUtils.remove(SOCK, { ignoreAbsent: true });
                  const file = Cc["@mozilla.org/file/local;1"].createInstance(
                    Ci.nsIFile,
                  );
                  file.initWithPath(SOCK);
                  server = Cc["@mozilla.org/network/server-socket;1"].createInstance(
                    Ci.nsIServerSocket,
                  );
                  // initWithFilename needs the nsIFile above, not a path string. 0600
                  // keeps the endpoint to this user.
                  server.initWithFilename(file, 0o600, -1);
                  server.asyncListen({
                    onSocketAccepted(_s, transport) {
                      try {
                        transport.close(0);
                      } catch (e) {}
                      log("event");
                      // colors.json and zen.css are separate Matugen outputs, so the
                      // hook can fire before the sheet lands. A one-shot settle delay
                      // (not a poll) avoids reading the previous palette.
                      setTimeout(syncAll, 500);
                    },
                    onStopListening() {
                      server = null;
                    },
                  });
                  Services.obs.addObserver(
                    {
                      observe() {
                        try {
                          if (server) server.close();
                        } catch (e) {}
                        IOUtils.remove(SOCK, { ignoreAbsent: true }).catch(() => {});
                      },
                    },
                    "quit-application-granted",
                  );
                  log("listening " + SOCK);
                  return true;
                } catch (e) {
                  server = null;
                  log("listen failed: " + e.message);
                  return false;
                }
              }

              async function init() {
                try {
                  const mod = await ChromeUtils.importESModule(
                    "resource:///modules/zen/boosts/ZenBoostsManager.sys.mjs",
                  );
                  manager = mod.gZenBoostsManager;
                } catch (e) {
                  log("ZenBoostsManager unavailable: " + e.message);
                  console.error(LOG, "ZenBoostsManager unavailable: " + e.message);
                  return;
                }
                log("manager ready, domains=" + manager.registeredDomains.size);

                // The manager fills its map asynchronously in the constructor. Writing
                // before that read finishes would persist an empty map and drop every
                // existing boost, so wait for the first update notification (or for the
                // map to be populated) before touching anything.
                const markLoaded = () => {
                  if (loaded) return;
                  loaded = true;
                  log("store loaded");
                  sweep();
                };
                Services.obs.addObserver({ observe: markLoaded }, "zen-boosts-update");
                if (manager.registeredDomains && manager.registeredDomains.size) {
                  markLoaded();
                } else {
                  setTimeout(markLoaded, 3000);
                }

                // Catch up on a Matugen run that happened while Zen was closed.
                await refresh();
                await syncChromeCSS();
                sweep();

                // Tabs restored lazily are still picked up by TabSelect/TabOpen and by
                // every event, so the timer is only a safety net for the case where the
                // socket cannot be bound at all.
                if (!(await listen())) {
                  setInterval(syncAll, POLL_MS);
                }
              }

              init().catch((e) => {
                log("init failed: " + e.message);
                console.error(LOG, "init: " + e.message);
              });
            })();
          '')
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
      patchedZen =
        pkgs.stdenv.mkDerivation {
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
        }
        // {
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

        # uBlock Origin, force-installed so it stays present and enabled.
        policies.ExtensionSettings."uBlock0@raymondhill.net" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          installation_mode = "force_installed";
        };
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

          # fx-autoconfig's bootstrap: config.js registers chrome/utils/chrome.manifest,
          # which is what makes chrome/JS/*.uc.js load.
          run rm -rf "$profile/chrome/utils"
          run ln -sfn "${fxAutoconfig}/profile/chrome/utils" "$profile/chrome/utils"
        done
      '';

      # Restarting DMS re-runs its Matugen pass, which rewrites dms/zen.css, so the
      # new palette is on screen right after `colmena apply`. A missing unit (first
      # install, no user session) must not fail the activation.
      home.activation.reloadMatugen = lib.hm.dag.entryAfter [ "zenProfiles" ] ''
        run systemctl --user restart dms.service || true
      '';

      # Runs first: the palette is re-read even if cursor matching fails afterwards.
      theming.matugen.hooks = [
        {
          order = 10;
          package = reloadPalette;
        }
      ];
    };

  flake-file.inputs.zen-browser = {
    url = "github:0xc000022070/zen-browser-flake";
    inputs.nixpkgs.follows = "nixpkgs";
    inputs.home-manager.follows = "home-manager";
  };
}
