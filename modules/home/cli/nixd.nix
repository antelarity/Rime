{ pkgs, ... }:
{
  # Nix language server for Zed.
  home.packages = [ pkgs.nixd ];
}