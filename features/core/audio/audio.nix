{ ... }:
{
  den.aspects.core.audio.audio.nixos = { ... }: {
    services.pipewire.enable = true;
    # cava and pamixer use the Pulse server.
    services.pipewire.pulse.enable = true;
  };
}
