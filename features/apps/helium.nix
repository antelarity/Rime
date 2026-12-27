{ den, inputs, ... }:
{
  flake-file.inputs.helium = {
    url = "github:oxcl/nix-flake-helium-browser";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.apps.helium = {
    includes = [ den.aspects.desktop.stylix ];

    nixos =
      { config, ... }:
      {
        imports = [ inputs.helium.nixosModules.default ];

        programs.helium = {
          enable = true;
          # hide the browser-drawn window controls with helium's bundled flag.
          flags = [ "--hide-window-buttons" ];
          policies = {
            BrowserSignin = 0;
            BrowserThemeColor = config.lib.stylix.colors.withHashtag.base00;
            PasswordManagerEnabled = false;
            SyncDisabled = true;
          };
        };
      };
  };
}
