{ ... }:
{
  den.aspects.audio.nixos = { ... }: {
    services.pipewire.enable = true;
    # Pulse server: cava and pamixer speak it.
    services.pipewire.pulse.enable = true;
  };

  den.aspects.pamixer.homeManager = { pkgs, ... }: {
    # Pulse volume control used by the niri media binds.
    home.packages = [ pkgs.pamixer ];
  };

  den.aspects.wireplumber.homeManager = { pkgs, ... }: {
    # PipeWire session manager; pipewire itself is a system service
    # (features/system/audio.nix).
    home.packages = [ pkgs.wireplumber ];
  };
}
