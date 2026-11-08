{ ... }:
{
  # gtk
  gtk.enable = true;

  xdg.configFile."kitty/kitty.conf".source = ../../config/kitty/kitty.conf;
  xdg.configFile."fastfetch/config.jsonc".source = ../../config/fastfetch/config.jsonc;
  xdg.configFile."btop/btop.conf".source = ../../config/btop/btop.conf;
  xdg.configFile."bat/config".source = ../../config/bat/config;
  xdg.configFile."micro/settings.json".source = ../../config/micro/settings.json;
}