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
      let
        colors = config.lib.stylix.colors;
        rgb =
          hex:
          let
            value = (builtins.fromTOML "v = 0x${hex}").v;
          in
          [
            (value / 65536)
            (builtins.bitAnd (value / 256) 255)
            (builtins.bitAnd value 255)
          ];
      in
      {
        imports = [ inputs.helium.nixosModules.default ];

        # helium ignores browser policy themes, so load the palette as a theme extension.
        environment.etc."helium-theme/manifest.json".text = builtins.toJSON {
          manifest_version = 3;
          name = "Nihil Black Theme";
          version = "1.0";
          theme.colors = {
            frame = rgb colors.base00;
            frame_inactive = rgb colors.base00;
            toolbar = rgb colors.base00;
            tab_text = rgb colors.base05;
            tab_background_text = rgb colors.base04;
            bookmark_text = rgb colors.base05;
            ntp_background = rgb colors.base00;
            ntp_text = rgb colors.base05;
            ntp_link = rgb colors.base06;
            button_background = rgb colors.base00;
            toolbar_button_icon = rgb colors.base05;
            omnibox_background = rgb colors.base00;
            omnibox_text = rgb colors.base05;
          };
        };

        programs.helium = {
          enable = true;
          # hide the browser-drawn window controls with helium's bundled flag.
          flags = [
            "--hide-window-buttons"
            "--load-extension=/etc/helium-theme"
          ];
          policies = {
            BrowserSignin = 0;
            PasswordManagerEnabled = false;
            SyncDisabled = true;
            DefaultSearchProviderEnabled = true;
            DefaultSearchProviderName = "Startpage";
            DefaultSearchProviderKeyword = "startpage.com";
            DefaultSearchProviderSearchURL = "https://www.startpage.com/sp/search?q={searchTerms}";
            DefaultSearchProviderSuggestURL = "https://www.startpage.com/osuggestions?q={searchTerms}";
            DefaultSearchProviderIconURL = "https://cdn.startpage.com/sp/cdn/favicons/2026/favicon.ico";
            DefaultSearchProviderEncodings = [ "UTF-8" ];
          };
        };
      };
  };
}
