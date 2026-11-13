{ config, lib, pkgs, ... }:

let
  # ~/.zen only: nixpkgs forces MOZ_LEGACY_PROFILES=1; update if the profile resets.
  zenProfile = ".zen/jh5e32x2.Default Profile";

  # Zen theming entrypoint. The colours live in
  # ${config.xdg.configHome}/dms/zen.css, which DMS regenerates with Matugen on
  # every wallpaper/theme change; this file only imports it, so no colour is
  # ever duplicated here. The path is derived, never hardcoded.
  userChrome = pkgs.writeText "zen-userChrome.css" ''
    /* DMS/Matugen-generated stylesheet. */
    @import url("file://${config.xdg.configHome}/dms/zen.css");
  '';

  userJs = pkgs.writeText "zen-user.js" ''
    user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
  '';

  # userChrome.css never reaches web content, so the new-tab page keeps the
  # default blue background. Import the same DMS sheet here for its :root
  # custom properties and paint the page with the one DMS actually generates.
  userContent = pkgs.writeText "zen-userContent.css" ''
    @import url("file://${config.xdg.configHome}/dms/zen.css");

    @-moz-document url-prefix("about:newtab"), url-prefix("about:blank"), url-prefix("about:home") {
      html,
      body {
        background-color: var(--zen-main-browser-background, #1e1e2e) !important;
      }
    }
  '';
in
{
  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;
    profiles.default.isDefault = true;
  };

  # Profiles are mutable and multiply over time, so both files are linked in at
  # activation time instead of being owned by home.file.
  home.activation.zenProfiles = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    for profile in "$HOME/${zenProfile}" "$HOME"/.zen/*/; do
      profile="''${profile%/}"

      # The declared profile is seeded even before Zen first starts; any other
      # directory only counts when it holds a real profile.
      if [ "$profile" != "$HOME/${zenProfile}" ]; then
        [ -f "$profile/prefs.js" ] || [ -f "$profile/times.json" ] || continue
      fi

      run mkdir -p "$profile/chrome"
      run ln -sfn "${userChrome}" "$profile/chrome/userChrome.css"
      run ln -sfn "${userContent}" "$profile/chrome/userContent.css"
      run ln -sfn "${userJs}" "$profile/user.js"
    done
  '';

  # Restarting DMS re-runs its Matugen pass, which rewrites dms/zen.css, so the
  # new palette is on screen right after `nh os switch`. A missing unit (first
  # install, no user session) must not fail the activation.
  home.activation.reloadMatugen = lib.hm.dag.entryAfter [ "zenProfiles" ] ''
    run systemctl --user restart dms.service || true
  '';
}
