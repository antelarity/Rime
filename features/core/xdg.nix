{ ... }:
{
  den.aspects.core.xdg.homeManager = { config, ... }: {
    # Screenshot tools save to <PicturesLocation>/Screenshots.
    # Without user-dirs.dirs, PicturesLocation is empty.
    xdg.enable = true;
    xdg.userDirs = {
      enable = true;
      pictures = "${config.home.homeDirectory}/Pictures";
      createDirectories = true;
    };
  };
}
