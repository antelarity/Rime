{ ... }:
{
  den.aspects.wl-clipboard.homeManager = { pkgs, ... }: {
    # wl-copy/wl-paste for Nihil's clipboard binds.
    home.packages = [ pkgs.wl-clipboard ];
  };
}
