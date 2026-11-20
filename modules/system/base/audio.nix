{ ... }:
{
  flake.aspects.audio.nixos = { ... }: {
    services.pipewire.enable = true;
    # Pulse server: cava, pamixer and DMS all speak it.
    services.pipewire.pulse.enable = true;
  };
}
