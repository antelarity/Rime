{ ... }:
{
  # Plain CLI/TUI app config, declared here instead of symlinked from config/.
  # kitty and micro come from configuration.nix's systemPackages, so these
  # modules only generate config (package = null) and install no second copy.

  programs.kitty = {
    enable = true;
    package = null;
    settings = {
      hide_window_decorations = "yes";
      confirm_os_window_close = 0;
    };
    # Dux/Matugen rewrites that colours file on every wallpaper change. The
    # include lands before the sorted settings block, but no setting here
    # touches colours, so the generated theme still wins where it matters.
    extraConfig = "include dank-theme.conf";
    # The module would otherwise emit its own `shell_integration no-rc`
    # default (and patch zsh); keep kitty's upstream default instead.
    shellIntegration.mode = null;
  };

  programs.btop = {
    enable = true;
    settings = {
      update_ms = 1000;
      color_theme = "Default";
      truecolor = true;
      theme_background = false;
      graph_symbol = "braille";
      shown_boxes = "cpu mem net proc";
      rounded_corners = true;
    };
  };

  programs.fastfetch = {
    enable = true;
    settings = {
      "$schema" = "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json";
      logo = {
        type = "auto";
        source = "nixos";
        padding.right = 2;
      };
      display.separator = " ➔ ";
      modules = [
        "title"
        "separator"
        "os"
        "host"
        "kernel"
        "uptime"
        "packages"
        "shell"
        "display"
        "wm"
        "terminal"
        "cpu"
        "gpu"
        "memory"
        "break"
        "colors"
      ];
    };
  };

  programs.bat = {
    enable = true;
    config = {
      theme = "ansi";
      style = "numbers,changes,header";
      map-syntax = [
        "*.ino:C++"
        ".ignore:Git Ignore"
      ];
    };
  };

  programs.micro = {
    enable = true;
    package = null;
    settings = {
      colorscheme = "simple";
      savecursor = true;
      syntax = true;
      clipboard = "external";
    };
  };
}
