{ pkgs, ... }:
{
  # `grep` aliases to rg in shell.nix.
  home.packages = [ pkgs.ripgrep ];
}