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
      zenPackage = inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.twilight;
      pkg = import ./_package.nix { inherit pkgs lib zenPackage; };
      assets = import ./_assets.nix { inherit pkgs config; };
      activation = import ./_activation.nix {
        inherit lib;
        inherit (assets)
          userChrome
          userContent
          matugenBoosts
          userJs
          ;
        inherit (pkg) fxAutoconfig;
        shellRestart = config.shell.restart;
      };
    in
    {
      imports = [ inputs.zen-browser.homeModules.twilight ];

      programs.zen-browser = {
        enable = true;
        setAsDefaultBrowser = true;
        package = pkg.patchedZen;
        profiles.default.isDefault = true;

        # uBlock Origin, force-installed so it stays present and enabled.
        policies.ExtensionSettings."uBlock0@raymondhill.net" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          installation_mode = "force_installed";
        };
      };

      home.activation.zenProfiles = activation.zenProfiles;
      home.activation.reloadMatugen = lib.mkIf (config.shell.restart != null) activation.reloadMatugen;

      # Runs first: the palette is re-read even if cursor matching fails afterwards.
      theming.matugen.hooks = [
        {
          order = 10;
          package = assets.reloadPalette;
        }
      ];
    };

  flake-file.inputs.zen-browser = {
    url = "github:0xc000022070/zen-browser-flake";
    inputs.nixpkgs.follows = "nixpkgs";
    inputs.home-manager.follows = "home-manager";
  };
}
