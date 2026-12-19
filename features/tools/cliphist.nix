{ ... }:
{
  den.aspects.tools.cliphist.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.cliphist ];
  };
}
