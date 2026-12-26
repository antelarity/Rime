{ ... }:
{
  den.aspects.core.audio.audio.nixos = { ... }: {
    services.pipewire.enable = true;
    # cava and pamixer use the pulse server.
    services.pipewire.pulse.enable = true;
  };
}
