{ pkgs, ... }:
{
  # Animated pipes terminal screensaver; the binary is `pipes.sh`.
  home.packages = [ pkgs.pipes ];
}