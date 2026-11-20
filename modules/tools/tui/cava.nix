{ ... }:
{
  flake.aspects.cava.homeManager = { pkgs, config, ... }: {
    # Reads from PipeWire's Pulse server (system/base/audio.nix), so the stock pulse
    # input works without a config file — but the stock gradient is cava's own
    # cyan/magenta, which ignores the wallpaper. Matugen renders this template to
    # ~/.config/cava/config instead; it is not an HM file, or the store symlink
    # would block the rewrite.
    home.packages = [ pkgs.cava ];

    xdg.configFile."matugen/templates/cava.ini".text = ''
      [general]
      framerate = 60
      bars = 0

      [input]
      method = pulse
      source = auto

      [output]
      method = ncurses
      channels = mono

      [smoothing]
      noise_reduction = 0.77

      # 8 of cava's 24 rows, dark to bright, all within the wallpaper's primary
      # family so the visualiser reads as part of the theme in light and dark.
      [color]
      gradient = 1
      gradient_count = 5
      gradient_color_1 = '{{colors.surface_container_highest.default.hex}}'
      gradient_color_2 = '{{colors.surface_variant.default.hex}}'
      gradient_color_3 = '{{colors.outline.default.hex}}'
      gradient_color_4 = '{{colors.secondary.default.hex}}'
      gradient_color_5 = '{{colors.primary.default.hex}}'
    '';

    # cava's palette is its own, not the terminal's.
    theming.matugen.templates.cava = {
      input = "${config.xdg.configHome}/matugen/templates/cava.ini";
      output = "${config.xdg.configHome}/cava/config";
    };
  };
}
