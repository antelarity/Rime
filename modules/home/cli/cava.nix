{ pkgs, ... }:
{
  # Reads from PipeWire's Pulse server (enabled in configuration.nix), so the
  # stock pulse input works without a config file.
  home.packages = [ pkgs.cava ];
}