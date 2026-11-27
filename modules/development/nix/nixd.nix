{ ... }:
{
  den.aspects.nixd.homeManager = { pkgs, ... }: {
    # Nix language server for Zed (apps/zed/ points at this binary).
    home.packages = [ pkgs.nixd ];
  };
}
