{ pkgs, ... }:
{
  # PipeWire session manager; pipewire itself is a system service.
  home.packages = [ pkgs.wireplumber ];
}