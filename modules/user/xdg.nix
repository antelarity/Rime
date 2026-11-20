{ ... }:
{
  flake.aspects.xdg.homeManager = { config, pkgs, ... }: {
    # gtk.enable only: the cursor theme is wallpaper-owned and set through
    # gsettings by the Matugen hook, so nothing here pins it
    # (desktop/theme/cursor.nix).
    gtk.enable = true;

    # user-dirs.dirs gives every tool a $XDG_PICTURES_DIR. DMS builds its
    # screenshot path as <PicturesLocation>/Screenshots (NiriService.qml), and
    # a missing user-dirs.dirs leaves that location empty, so screenshots
    # would not land in ~/Pictures/Screenshots.
    xdg.enable = true;
    xdg.userDirs = {
      enable = true;
      pictures = "${config.home.homeDirectory}/Pictures";
    };

    # Icon theme for GTK/app-grid lookups, not a CLI tool.
    home.packages = [ pkgs.nixos-icons ];
  };
}
