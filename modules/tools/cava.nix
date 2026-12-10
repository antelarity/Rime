{ ... }:
{
  den.aspects.cava.homeManager =
    {
      pkgs,
      config,
      lib,
      ...
    }:
    {
      home.packages = [ pkgs.cava ];

      # rime-theme-apply writes the active palette to the state dir. A symlink,
      # not a store copy, so the next cava launch after a theme switch reads the
      # freshly written file without a rebuild.
      xdg.configFile."cava/config".source =
        config.lib.file.mkOutOfStoreSymlink "${config.xdg.stateHome}/rime/active/cava.conf";

      # cava has no live reload; it reads the config on next launch.
      rime.theme.apps.cava = {
        write = "mkOutOfStoreSymlink";
        dark = ''
          [general]
          framerate = 60

          [input]
          method = pipewire
          source = auto

          [output]
          method = ncurses

          [color]
          background = '${config.rime.theme.palette.dark.cava.background}'
          foreground = '${config.rime.theme.palette.dark.cava.foreground}'
          gradient = 1
          gradient_color_1 = '${config.rime.theme.palette.dark.cava.gradient_color_1}'
          gradient_color_2 = '${config.rime.theme.palette.dark.cava.gradient_color_2}'
        '';
        light = ''
          [general]
          framerate = 60

          [input]
          method = pipewire
          source = auto

          [output]
          method = ncurses

          [color]
          background = '${config.rime.theme.palette.light.cava.background}'
          foreground = '${config.rime.theme.palette.light.cava.foreground}'
          gradient = 1
          gradient_color_1 = '${config.rime.theme.palette.light.cava.gradient_color_1}'
          gradient_color_2 = '${config.rime.theme.palette.light.cava.gradient_color_2}'
        '';
        reload = "";
      };
    };
}
