{ ... }:
{
  flake.aspects.wireplumber.homeManager = { pkgs, ... }: {
    # PipeWire session manager; pipewire itself is a system service (system/base/audio.nix).
    home.packages = [ pkgs.wireplumber ];
  };
}
