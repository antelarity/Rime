{ ... }:
{
  den.aspects.audio.nixos = { ... }: {
    services.pipewire.enable = true;
    # Pulse server: cava and pamixer speak it.
    services.pipewire.pulse.enable = true;
  };
}
