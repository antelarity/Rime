{ ... }:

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

  # zen css (DMS/Matugen writes ~/.config/dms/zen.css)
  home.file."${zenProfile}/chrome/userChrome.css".source = ../../config/zen/userChrome.css;
  home.file."${zenProfile}/user.js".text = ''
    user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
  '';
}