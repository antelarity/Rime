{ ... }:
{
  flake.aspects.kitty = {
    nixos = { pkgs, ... }: {
      environment.systemPackages = [ pkgs.kitty ];
    };

    homeManager = { ... }: {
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
        # Dux/Matugen rewrites that colours file on every wallpaper change. The
        # include lands before the sorted settings block, but no setting here
        # touches colours, so the generated theme still wins where it matters.
        extraConfig = "include dank-theme.conf";
        # The module would otherwise emit its own `shell_integration no-rc`
        # default (and patch zsh); keep kitty's upstream default instead.
        shellIntegration.mode = null;
      };
    };
  };
}
