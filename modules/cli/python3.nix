{ ... }:
{
  flake.aspects.python3.homeManager = { pkgs, ... }: {
    # General-purpose interpreter for one-off scripts.
    home.packages = [ pkgs.python3 ];
  };
}
