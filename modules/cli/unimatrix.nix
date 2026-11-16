{ ... }:
{
  flake.aspects.unimatrix.homeManager = { pkgs, ... }: {
    # Matrix rain, faster than cmatrix and needs no C build.
    home.packages = [ pkgs.unimatrix ];
  };
}
