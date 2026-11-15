{ pkgs, ... }:
{
  # `ls`/`ll`/`tree` alias to eza in shell.nix.
  home.packages = [ pkgs.eza ];
}