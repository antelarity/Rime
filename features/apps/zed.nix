{ den, inputs, ... }:
{
  den.aspects.apps.zed = {
    includes = [ den.aspects.desktop.stylix ];

    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        stylix = config.lib.stylix.colors;
        colors = stylix.withHashtag;
        background = colors.base00;
        raised = colors.base01;
        surface = colors.base02;
        faint = colors.base03;
        muted = colors.base04;
        text = colors.base05;
        accent = colors.base06;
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
                  # home manager requires these dummy values to evaluate its options tree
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

            theme = "Base16 ${stylix.scheme-name}";

            # match kitty: crush stylix surface shades to the scheme background and use its foreground
            # base16 paints syntax and deletion tokens with base08; keep red for errors only
            theme_overrides = {
              "Base16 ${stylix.scheme-name}" = {
                "background" = background;
                "editor.background" = background;
                "editor.gutter.background" = background;
                "editor.subheader.background" = background;
                "surface.background" = background;
                "elevated_surface.background" = background;
                "panel.background" = background;
                "panel.focused_border" = background;
                "pane.focused_border" = background;
                "title_bar.background" = background;
                "status_bar.background" = background;
                "tab_bar.background" = background;
                "tab.inactive_background" = background;
                "toolbar.background" = background;
                "element.background" = background;
                "terminal.background" = background;

                "text" = text;
                "editor.foreground" = text;
                "terminal.foreground" = text;

                "version_control.deleted" = muted;
                "version_control.word_deleted" = faint;
                "deleted" = muted;
                "deleted.background" = raised;
                "deleted.border" = surface;

                syntax = {
                  label = {
                    color = accent;
                  };
                  link_text = {
                    color = text;
                  };
                  property = {
                    color = text;
                  };
                  "punctuation.list_marker" = {
                    color = muted;
                  };
                  "punctuation.markup" = {
                    color = muted;
                  };
                  tag = {
                    color = accent;
                  };
                  variable = {
                    color = text;
                  };
                };
              };
            };
          };
        };
      };
  };
}
