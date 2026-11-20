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
      # Wallpapers sits next to Screenshots. extraConfig entries are part of
      # the directories createDirectories materializes, so declaring it here
      # creates ~/Pictures/Wallpapers on activation instead of leaving it to
      # whichever tool happens to point at it first.
      extraConfig.WALLPAPERS = "${config.home.homeDirectory}/Pictures/Wallpapers";
      createDirectories = true;
    };

    # Icon theme for GTK/app-grid lookups, not a CLI tool.
    home.packages = [ pkgs.nixos-icons ];
  };
}
