{ pkgs, config, ... }:
let
  # Vendored pure: fastfetch's `kitty` logo type needs an image file, and the
  # webp is transcoded by imagemagick inside the kitty terminal protocol.
  # Pinned to a commit so the hash below cannot go stale under us.
  fastfetchLogo = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/borko17/fastfetch-config/d796b233ee12333c307d5902d3124884f7a84080/fastfetch/logo/nixos_logo_1.webp";
    hash = "sha256-xZ9XcH7rtLaTOQABKtg0ltTXJLn+Y/P5wZZ0t34EIh0=";
  };

  # Matugen template: fastfetch parses hex colours into 24-bit SGR itself, so
  # the palette stays in the generated scheme instead of literal escape codes.
  # output/text = on_surface, separator = outline, keys/title = primary.
  fastfetchConfig = pkgs.writeText "matugen-fastfetch.jsonc" ''
    {
      "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
      "logo": {
        "type": "kitty",
        "source": "${config.xdg.configHome}/fastfetch/images/nixos-colored.png",
        "width": 28,
        "height": 13,
        "padding": { "top": 2, "left": 2 }
      },
      "display": {
        "separator": " ",
        "color": {
          "keys": "{{colors.primary.default.hex}}",
          "title": "{{colors.primary.default.hex}}",
          "output": "{{colors.on_surface.default.hex}}",
          "separator": "{{colors.outline.default.hex}}"
        }
      },
      "modules": [
        "break",
        "break",
        { "type": "title", "keyWidth": 10 },
        "break",
        { "type": "os", "key": "\uf313 ", "keyColor": "{{colors.primary.default.hex}}" },
        { "type": "kernel", "key": "\uf17c ", "keyColor": "{{colors.primary.default.hex}}" },
        { "type": "packages", "key": "\uf487 ", "format": "{all} (nix)", "keyColor": "{{colors.primary.default.hex}}" },
        { "type": "shell", "key": "\uf120 ", "keyColor": "{{colors.primary.default.hex}}" },
        { "type": "terminal", "key": "󰆍 ", "keyColor": "{{colors.primary.default.hex}}" },
        { "type": "wm", "key": "\uf2d0 ", "keyColor": "{{colors.primary.default.hex}}" },
        { "type": "cursor", "key": "\uf245 ", "keyColor": "{{colors.primary.default.hex}}" },
        { "type": "terminalfont", "key": "\uf031 ", "keyColor": "{{colors.primary.default.hex}}" },
        { "type": "uptime", "key": "󰅐 ", "keyColor": "{{colors.primary.default.hex}}" },
        { "type": "datetime", "key": "󰃭 ", "format": "{1}-{3}-{11}", "keyColor": "{{colors.primary.default.hex}}" },
        { "type": "media", "key": "\uf001 ", "keyColor": "{{colors.primary.default.hex}}" },
        "break",
        "break"
      ]
    }
  '';
in
{
  # CLI packages and declarative app config in one place. Plain CLI/TUI app
  # config is declared here instead of symlinked from config/. kitty and micro
  # come from configuration.nix's systemPackages, so those modules only generate
  # config (package = null) and install no second copy.
  home.packages = with pkgs; [
    git
    nix-output-monitor
    nvd
    wl-clipboard
    cliphist
    pamixer
    wireplumber
    eza
    ripgrep
    nixos-icons
    # the Matugen cursor hook reads the color template with jq and recolours
    # the fastfetch logo with magick
    jq
    python3
    imagemagick
    nixd
    # fastfetch's config is wallpaper-owned: Matugen renders the template below
    # into ~/.config/fastfetch/config.jsonc on every palette change, so that
    # path must not be a home-manager file. Only the package is declared.
    fastfetch
  ];

  programs.kitty = {
    enable = true;
    # Remove resize overlay
    package = pkgs.kitty.overrideAttrs (oldAttrs: {
      postPatch = (oldAttrs.postPatch or "") + ''
        substituteInPlace kitty/window.c \
          --replace-fail "draw_resizing_text" "// draw_resizing_text"
      '';
    });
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

  # The hook reads this as the recolour source; the generated PNG next to it
  # is Matugen-owned and therefore never a home-manager file.
  home.file.".config/fastfetch/images/nixos-logo.webp".source = fastfetchLogo;

  xdg.configFile."matugen/templates/fastfetch.jsonc".source = fastfetchConfig;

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
