{ ... }:
{
  den.aspects.kitty = {
    nixos = { pkgs, ... }: {
      environment.systemPackages = [ pkgs.kitty ];
    };

    homeManager =
      { config, lib, ... }:
      let
        # Kitty consumes plain `key value` lines. Attrsets iterate sorted, so the
        # rendered ramp is deterministic.
        kittyConf = p: lib.concatStrings (lib.mapAttrsToList (n: v: "${n} ${v}\n") p);
      in
      {
        # kitty comes from the system package list, so this module only generates
        # config (package = null) and installs no second copy.
        programs.kitty = {
          enable = true;
          package = null;
          settings = {
            # Aesthetics
            hide_window_decorations = "yes";
            cursor_shape = "beam";
            cursor_trail = 1;
            cursor_trail_decay = "0.1 0.4";

            # Workflow
            copy_on_select = "yes";
            mouse_hide_wait = 2.0;
            strip_trailing_spaces = "smart";
            confirm_os_window_close = 0;

            # Performance
            repaint_delay = 10;
            input_delay = 3;
            sync_to_monitor = "yes";
          };
          # rime-theme-apply writes the active palette to the state dir; this
          # include loads the active ramp.
          extraConfig = ''
            include ${config.xdg.stateHome}/rime/active/kitty.conf
          '';
          # The module would otherwise emit its own `shell_integration no-rc`
          # default (and patch zsh); keep kitty's upstream default instead.
          shellIntegration.mode = null;
        };

        # Register the runtime colour ramp so rime-theme-apply writes it to
        # $XDG_STATE_HOME/rime/active/kitty.conf, which the include above loads.
        rime.theme.apps.kitty = {
          write = "include";
          dark = kittyConf config.rime.theme.palette.dark.kitty;
          light = kittyConf config.rime.theme.palette.light.kitty;
          reload = "pkill -SIGUSR1 kitty || true";
        };
      };
  };
}
