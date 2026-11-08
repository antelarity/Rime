{ pkgs, ... }:
let
  # The cursor theme lives once in the DMS config (it also drives niri's
  # cursor.kdl); mirror it into GTK/X11 so non-DMS apps match.
  dms = builtins.fromJSON (builtins.readFile ../../config/dms/settings.json);
in
{
  # gtk
  gtk.enable = true;

  home.pointerCursor = {
    enable = true;
    name = dms.cursorSettings.theme;
    package = pkgs.oreo-cursors-plus;
    size = dms.cursorSettings.size;
    gtk.enable = true;
    x11.enable = true;
  };

  xdg.configFile."kitty/kitty.conf".source = ../../config/kitty/kitty.conf;
  xdg.configFile."fastfetch/config.jsonc".source = ../../config/fastfetch/config.jsonc;
  xdg.configFile."btop/btop.conf".source = ../../config/btop/btop.conf;
  xdg.configFile."bat/config".source = ../../config/bat/config;
  xdg.configFile."micro/settings.json".source = ../../config/micro/settings.json;
}
