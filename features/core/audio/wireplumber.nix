{ ... }:
{
  den.aspects.core.audio.wireplumber.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.wireplumber ];
  };
}
