{ ... }:
{
  den.aspects.colmena.homeManager = { pkgs, ... }: {
    # Deployment CLI for hive.nix; same nixpkgs pin as the hive's meta.nixpkgs.
    home.packages = [ pkgs.colmena ];
  };
}
