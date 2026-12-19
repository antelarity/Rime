{ ... }:
{
  den.aspects.tools.eza.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.eza ];
  };
}
