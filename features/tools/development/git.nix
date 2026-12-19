{ ... }:
{
  den.aspects.tools.development.git.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.git ];
  };
}
