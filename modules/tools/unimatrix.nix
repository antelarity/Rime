{ ... }:
{
  den.aspects.unimatrix.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.unimatrix ];
  };
}
