{ pkgs, ... }:
{
  # General-purpose interpreter for one-off scripts.
  home.packages = [ pkgs.python3 ];
}