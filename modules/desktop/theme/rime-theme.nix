{ ... }:
{
  den.aspects.rime-theme.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.rime.theme = {
        palette = {
          dark = lib.mkOption {
            type = lib.types.attrs;
            default = {
              base = {
                bg = "#000000";
                fg = "#E8E8E8";
                surface = "#1A1A1A";
                surfaceAlt = "#242424";
                muted = "#666666";
                accent = "#D71921";
              };
              gtk = {
                theme = "adw-gtk3-dark";
                preferDark = true;
              };
              qt = { };
              kitty = {
                foreground = "#E8E8E8";
                background = "#000000";
                color0 = "#1A1A1A";
                color1 = "#D71921";
                color2 = "#8A8A8A";
                color3 = "#A8A8A8";
                color4 = "#666666";
                color5 = "#B8B8B8";
                color6 = "#999999";
                color7 = "#E8E8E8";
                color8 = "#333333";
                color9 = "#F03A41";
                color10 = "#A8A8A8";
                color11 = "#C8C8C8";
                color12 = "#888888";
                color13 = "#D0D0D0";
                color14 = "#B0B0B0";
                color15 = "#FFFFFF";
              };
              zen = { };
              zed = {
                name = "Nihil Dark";
              };
              fastfetch = {
                keys = "#D71921";
                title = "#E8E8E8";
                separator = "#666666";
              };
              cava = {
                background = "#000000";
                foreground = "#E8E8E8";
                gradient_color_1 = "#D71921";
                gradient_color_2 = "#E8E8E8";
              };
            };
            description = ''
              Static dark palette. Consumers read these anchors directly; the kitty
              ramp stays monochrome apart from the accent red in color1/color9.
            '';
          };

          light = lib.mkOption {
            type = lib.types.attrs;
            default = {
              base = {
                bg = "#FFFFFF";
                fg = "#000000";
                surface = "#F0F0F0";
                surfaceAlt = "#E0E0E0";
                muted = "#888888";
                accent = "#D71921";
              };
              gtk = {
                theme = "adw-gtk3";
                preferDark = false;
              };
              qt = { };
              kitty = {
                foreground = "#000000";
                background = "#FFFFFF";
                color0 = "#000000";
                color1 = "#D71921";
                color2 = "#888888";
                color3 = "#666666";
                color4 = "#AAAAAA";
                color5 = "#777777";
                color6 = "#999999";
                color7 = "#000000";
                color8 = "#666666";
                color9 = "#F03A41";
                color10 = "#777777";
                color11 = "#555555";
                color12 = "#999999";
                color13 = "#444444";
                color14 = "#888888";
                color15 = "#000000";
              };
              zen = { };
              zed = {
                name = "Nihil Light";
              };
              fastfetch = {
                keys = "#D71921";
                title = "#000000";
                separator = "#888888";
              };
              cava = {
                background = "#FFFFFF";
                foreground = "#000000";
                gradient_color_1 = "#D71921";
                gradient_color_2 = "#000000";
              };
            };
            description = ''
              Static light palette. Consumers read these anchors directly; the kitty
              ramp stays monochrome apart from the accent red in color1/color9.
            '';
          };
        };

        fonts = lib.mkOption {
          type = lib.types.attrsOf lib.types.str;
          default = {
            display = "Doto";
            body = "Space Grotesk";
            mono = "Space Mono";
            monoNerd = "JetBrainsMono Nerd Font";
          };
          description = "Mode-agnostic font families, keyed by role.";
        };

        cursor = lib.mkOption {
          type = lib.types.attrs;
          default = {
            name = "Bibata-Material-Noir";
            size = 24;
          };
          description = "Mode-agnostic cursor theme name and size.";
        };

        icons = lib.mkOption {
          type = lib.types.attrsOf lib.types.str;
          default = {
            dark = "Papirus-Dark";
            light = "Papirus-Light";
          };
          description = "Icon theme names per palette mode.";
        };

        apps = lib.mkOption {
          type = lib.types.attrsOf (
            lib.types.submodule {
              options = {
                target = lib.mkOption {
                  type = lib.types.str;
                  default = ""; # unused by the runtime script; kept optional
                };
                write = lib.mkOption {
                  type = lib.types.enum [
                    "include"
                    "mkOutOfStoreSymlink"
                    "relinquish"
                  ];
                };
                dark = lib.mkOption {
                  type = lib.types.lines;
                  default = "";
                };
                light = lib.mkOption {
                  type = lib.types.lines;
                  default = "";
                };
                reload = lib.mkOption {
                  type = lib.types.str;
                  default = "";
                };
              };
            }
          );
          default = { };
          description = ''
            Per-application theme fragments. Each entry names a target path, how it
            is written, and the dark/light payload plus an optional reload command.
          '';
        };
      };
    };
}
