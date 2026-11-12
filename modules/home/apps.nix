{ pkgs, ... }:
let
  # Vendored pure: fastfetch's `kitty` logo type needs an image file, and the
  # webp is converted by imagemagick inside the kitty terminal protocol.
  fastfetchLogo = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/borko17/fastfetch-config/main/fastfetch/logo/nixos_logo_1.webp";
    hash = "sha256-xZ9XcH7rtLaTOQABKtg0ltTXJLn+Y/P5wZZ0t34EIh0=";
  };
in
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
        # `kitty` (not kitty-direct) so the webp is transcoded instead of
        # rejected: kitty-direct is PNG-only.
        type = "kitty";
        source = "${fastfetchLogo}";
        width = 30;
        padding = {
          top = 1;
          right = 3;
        };
      };
      # MD3E catppuccin-ish truecolor; no separator glyphs.
      display = {
        separator = "";
        color = {
          keys = "38;2;203;166;247";
          title = "38;2;203;166;247";
          output = "38;2;205;214;244";
          separator = "38;2;108;112;134";
        };
      };
      modules = [
        "title"
        "os"
        "kernel"
        "uptime"
        "packages"
        "shell"
        "wm"
        "terminal"
        "cpu"
        "gpu"
        "memory"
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
