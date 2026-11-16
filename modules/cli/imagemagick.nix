{ ... }:
{
  flake.aspects.imagemagick.homeManager = { pkgs, ... }: {
    # The cursor hook recolours the fastfetch logo with magick.
    home.packages = [ pkgs.imagemagick ];
  };
}
