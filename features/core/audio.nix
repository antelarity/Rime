{ ... }:
{
  den.aspects.audio.nixos = { ... }: {
    services.pipewire.enable = true;
    # Pulse server: cava and pamixer speak it.
    services.pipewire.pulse.enable = true;
  };

  den.aspects.pamixer.homeManager = { pkgs, ... }: {
    # Pulse volume control used by the Nihil media binds.
    home.packages = [ pkgs.pamixer ];
  };

  den.aspects.wireplumber.homeManager = { pkgs, ... }: {
    # PipeWire session manager; pipewire itself is the system service above.
    home.packages = [ pkgs.wireplumber ];
  };
}
