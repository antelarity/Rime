{ ... }:
{
  den.aspects.xdg.homeManager = { config, pkgs, ... }: {
    # gtk.enable only: the cursor theme comes from rime.theme.cursor via
    # desktop/theme/cursor/, so nothing here pins it.
    gtk.enable = true;

    # user-dirs.dirs gives every tool a $XDG_PICTURES_DIR. Screenshot tools
    # build their save path as <PicturesLocation>/Screenshots, and a missing
    # user-dirs.dirs leaves that location empty, so screenshots would not land
    # in ~/Pictures/Screenshots.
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
