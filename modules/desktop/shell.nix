{ ... }:
{
  # Contract between the desktop shell (the panel/session daemon) and every
  # aspect that tints itself from it. Implementations declare what they provide;
  # consumers read these options and never name a concrete shell. Swapping DMS
  # for another shell means filling these in, not editing the consumers.
  den.aspects.shell = {
    nixos = { lib, ... }: {
      options.shell.ownsSession = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Whether the desktop shell starts the Wayland session itself. When
          true, a compositor must not spawn its own systemd user unit.
        '';
      };
    };

    homeManager = { config, lib, ... }: {
      options.shell = {
        restart = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = ''
            Command that restarts the shell, re-running its Matugen pass.
            Activation steps that need the palette on screen run it. Null
            means the shell repaints by itself or none is installed.
          '';
        };

        palette = {
          zen = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = ''
              CSS file with the shell's wallpaper colours, imported by Zen.
              Null means there is no shell palette to import.
            '';
          };
          gtk = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = ''
              GTK colour sheet, relative to the gtk-3.0/gtk-4.0 config dirs.
              Null means GTK keeps its own colours.
            '';
          };
          qt = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = ''
              Qt colour-scheme file regenerated per wallpaper. Null means
              qt6ct keeps its stock palette.
            '';
          };
        };

        cursorSize = lib.mkOption {
          type = lib.types.ints.positive;
          default = 24;
          description = ''
            Cursor size the shell configures. Single source for XCURSOR_SIZE
            and for the cursor theme's niri include.
          '';
        };

        zedTheme = {
          dark = lib.mkOption {
            type = lib.types.str;
            default = "One Dark";
            description = "Zed theme name for the shell's dark palette.";
          };
          light = lib.mkOption {
            type = lib.types.str;
            default = "One Light";
            description = "Zed theme name for the shell's light palette.";
          };
        };
      };

      # Default the shell's palette seams from the rime-theme palette. DMS/DUX
      # still set these at normal priority; this only supplies a fallback so
      # the shell contract and rime.theme agree.
      config = {
        shell.zedTheme.dark = lib.mkDefault config.rime.theme.palette.dark.zed.name;
        shell.zedTheme.light = lib.mkDefault config.rime.theme.palette.light.zed.name;
      };
    };
  };
}
