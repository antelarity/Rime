{ ... }:
{
  den.aspects.tools.wl-clipboard.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.wl-clipboard ];
  };
}
