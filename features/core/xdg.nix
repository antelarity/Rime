{ ... }:
{
  den.aspects.xdg.homeManager = { config, ... }: {
    # user-dirs.dirs gives every tool a $XDG_PICTURES_DIR. Screenshot tools
    # build their save path as <PicturesLocation>/Screenshots, and a missing
    # user-dirs.dirs leaves that location empty, so screenshots would not land
    # in ~/Pictures/Screenshots.
    xdg.enable = true;
    xdg.userDirs = {
      enable = true;
      pictures = "${config.home.homeDirectory}/Pictures";
      createDirectories = true;
    };
  };
}
