{ ... }:
{
  den.aspects.eza.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.eza ];
  };
}
