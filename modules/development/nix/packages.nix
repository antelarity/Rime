{ ... }:
{
  den.aspects.colmena.homeManager = { pkgs, ... }: {
    # Deployment CLI for hive.nix; same nixpkgs pin as the hive's meta.nixpkgs.
    home.packages = [ pkgs.colmena ];
  };

  den.aspects.nixd.homeManager = { pkgs, ... }: {
    # Nix language server for Zed (apps/zed/ points at this binary).
    home.packages = [ pkgs.nixd ];
  };

  den.aspects.nms.homeManager = { pkgs, ... }: {
    # no more secrets: the Sneakers decryption effect.
    home.packages = [ pkgs.nms ];
  };
}
