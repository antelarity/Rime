{ ... }:
{
  den.aspects.git.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.git ];
  };
}
