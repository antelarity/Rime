{ pkgs, ... }:
{
  # gtk. The cursor theme is wallpaper-owned and set through gsettings by the
  # Matugen hook, so nothing here pins it (see modules/home/cursor.nix).
  gtk.enable = true;

  # Icon theme for GTK/app-grid lookups, not a CLI tool.
  home.packages = [ pkgs.nixos-icons ];
}
