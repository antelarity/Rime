{ ... }:
{
  den.aspects.tools.libnotify.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.libnotify ];
  };
}
