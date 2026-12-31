{ ... }:
{
  den.aspects.tools.development.colmena.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.colmena ];
  };
}
