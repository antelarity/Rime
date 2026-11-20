{ ... }:
{
  flake.aspects.python3.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.python3 ];
  };
}
