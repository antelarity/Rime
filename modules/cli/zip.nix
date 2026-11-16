{ ... }:
{
  flake.aspects.zip.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.zip ];
  };
}
