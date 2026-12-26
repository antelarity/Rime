{ den, ... }:
{
  den.aspects.apps.zed = {
    includes = [ den.aspects.desktop.stylix ];

    homeManager =
      {
        config,
        inputs,
        lib,
        pkgs,
        ...
      }:
      let
        colors = config.lib.stylix.colors;
      in
      {
        stylix.targets.zed = {
          enable = true;
          colors.enable = true;
          fonts.enable = true;
          inputs.enable = true;
        };

        programs.zed-editor = {
          enable = true;
          extensions = [
            "nix"
            "toml"
            "elixir"
            "make"
            "git-firefly"
          ];

          userSettings = {
            title_bar = {
              show = "never";
              show_onboarding_banner = false;
              show_project_items = false;
              show_branch_name = false;
              show_user_menu = false;
            };
            tab_bar.show = false;
            toolbar = {
              breadcrumbs = false;
              quick_actions = false;
            };
            status_bar."experimental.show" = false;

            scrollbar.show = "never";
            indent_guides.enabled = false;
            gutter = {
              folds = false;
              runnables = false;
            };

            project_panel = {
              scrollbar.show = "never";
              indent_guides.show = "never";
              git_status = false;
            };

            lsp.nixd = {
              binary.path = lib.getExe pkgs.nixd;
              initialization_options = {
                nixpkgs.expr = "import ${pkgs.path} { }";
                options = {
                  nixos.expr = "(import ${pkgs.path}/nixos { configuration = { }; }).options";
                  # home manager requires these dummy values to evaluate its options tree.
                  "home-manager".expr =
                    "(import ${inputs.home-manager}/modules { configuration = { home.stateVersion = \"26.05\"; home.username = \"user\"; home.homeDirectory = \"/home/user\"; }; pkgs = import ${pkgs.path} { }; }).options";
                };
                formatting.command = [ "nixfmt" ];
              };
            };
            languages.Nix.language_servers = [
              "nixd"
              "!nil"
            ];

            features.edit_prediction_provider = "none";
            telemetry = {
              diagnostics = false;
              metrics = false;
            };

            theme = "Base16 ${colors.scheme-name}";

            # match kitty: crush stylix surface shades to the scheme background and use its foreground.
            experimental.theme_overrides = {
              "background" = colors.withHashtag.base00;
              "editor.background" = colors.withHashtag.base00;
              "editor.gutter.background" = colors.withHashtag.base00;
              "editor.subheader.background" = colors.withHashtag.base00;
              "surface.background" = colors.withHashtag.base00;
              "elevated_surface.background" = colors.withHashtag.base00;
              "panel.background" = colors.withHashtag.base00;
              "title_bar.background" = colors.withHashtag.base00;
              "status_bar.background" = colors.withHashtag.base00;
              "tab_bar.background" = colors.withHashtag.base00;
              "tab.inactive_background" = colors.withHashtag.base00;
              "toolbar.background" = colors.withHashtag.base00;
              "element.background" = colors.withHashtag.base00;
              "terminal.background" = colors.withHashtag.base00;

              "text" = colors.withHashtag.base05;
              "editor.foreground" = colors.withHashtag.base05;
              "terminal.foreground" = colors.withHashtag.base05;
            };
          };
        };
      };
  };
}
