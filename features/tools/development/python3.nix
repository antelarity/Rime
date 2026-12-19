{ ... }:
{
  den.aspects.tools.development.python3.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.python3 ];
  };
}
