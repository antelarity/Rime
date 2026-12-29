{ den, ... }:
{
  den.aspects.core.includes = with den.aspects.core; [
    audio
    graphics
    hardware
    home-manager
    network
    performance
    persistence
    roles
    security
    storage
    user-profile
    xdg
  ];
}
