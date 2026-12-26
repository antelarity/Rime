{ ... }:
{
  den.aspects.core.xdg.homeManager = { config, ... }: {
    # screenshot tools save to <pictureslocation>/screenshots.
    # without user-dirs.dirs, pictureslocation is empty.
    xdg.enable = true;
    xdg.userDirs = {
      enable = true;
      pictures = "${config.home.homeDirectory}/Pictures";
      createDirectories = true;
    };
  };
}
