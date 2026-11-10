{ config, ... }:

let
  # ~/.zen only: nixpkgs forces MOZ_LEGACY_PROFILES=1; update if the profile resets.
  zenProfile = ".zen/jh5e32x2.Default Profile";
in
{
  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;
    profiles.default.isDefault = true;
  };

  # Zen theming entrypoint. The colors themselves live in
  # ${config.xdg.configHome}/dms/zen.css, which DMS regenerates with Matugen on
  # every wallpaper/theme change; this file only imports it, so no colour is
  # ever duplicated here. The path is derived, never hardcoded.
  home.file."${zenProfile}/chrome/userChrome.css".text = ''
    /* DMS/Matugen-generated stylesheet. */
    @import url("file://${config.xdg.configHome}/dms/zen.css");
  '';

  home.file."${zenProfile}/user.js".text = ''
    user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
  '';
}
