{ ... }:
{
  den.aspects.core.audio.pamixer.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.pamixer ];
  };
}
