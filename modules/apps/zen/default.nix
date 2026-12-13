{ inputs, ... }:
{
  den.aspects.zen.homeManager =
    { pkgs, ... }:
    {
      imports = [ inputs.zen-browser.homeModules.twilight ];

      programs.zen-browser = {
        enable = true;
        setAsDefaultBrowser = true;
        package = inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.twilight;
        profiles.default.isDefault = true;

        # uBlock Origin, force-installed so it stays present and enabled.
        policies.ExtensionSettings."uBlock0@raymondhill.net" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          installation_mode = "force_installed";
        };
      };
    };

}
