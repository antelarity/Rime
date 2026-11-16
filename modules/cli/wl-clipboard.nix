{ ... }:
{
  flake.aspects.wl-clipboard.homeManager = { pkgs, ... }: {
    # wl-copy/wl-paste for niri's clipboard binds.
    home.packages = [ pkgs.wl-clipboard ];
  };
}
