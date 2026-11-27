{ ... }:
{
  den.aspects.pamixer.homeManager = { pkgs, ... }: {
    # Pulse volume control used by the niri media binds.
    home.packages = [ pkgs.pamixer ];
  };

  den.aspects.wireplumber.homeManager = { pkgs, ... }: {
    # PipeWire session manager; pipewire itself is a system service
    # (system/audio/audio.nix).
    home.packages = [ pkgs.wireplumber ];
  };
}
