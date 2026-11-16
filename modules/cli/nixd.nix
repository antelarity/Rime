{ ... }:
{
  flake.aspects.nixd.homeManager = { pkgs, ... }: {
    # Nix language server for Zed (apps/zed.nix points at this binary).
    home.packages = [ pkgs.nixd ];
  };
}
