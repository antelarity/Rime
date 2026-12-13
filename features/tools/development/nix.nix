{ inputs, ... }:
{
  den.aspects.colmena.homeManager = { pkgs, ... }: {
    # Deployment CLI for hive.nix; same nixpkgs pin as the hive's meta.nixpkgs.
    home.packages = [ pkgs.colmena ];
  };

  den.aspects.nix-tools.nixos =
    { lib, pkgs, ... }:
    {
      # Determinate Nix is wired through its flake module, but disabled here:
      # FlakeHub and install.determinate.systems are throttled on this network,
      # and the nix-src source build fails on nixpkgs' wasmtime packaging.
      # Flip determinate.enable and drop nix.package once those are reachable.
      imports = [ inputs.determinate.nixosModules.default ];
      determinate.enable = false;
      nix.package = pkgs.nix;

      nixpkgs.config.allowUnfree = true;

      nix.settings = {
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        auto-optimise-store = true;

        max-jobs = "auto";
        cores = 0;

        # Build from source if a cache times out instead of aborting the deploy
        fallback = true;
        connect-timeout = 5;
        stalled-download-timeout = 15;
        download-attempts = 2;

        # Yandex mirror uses the official cache.nixos.org signing key
        substituters = lib.mkForce [
          "https://yandex.ru"
          "https://cache.nixos.org"
          "https://cache.nixos-cuda.org"
          "https://nix-community.cachix.org"
          "https://cache.numtide.com"
          "https://prismlauncher.cachix.org"
        ];
        trusted-public-keys = lib.mkForce [
          "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
          "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          "cache.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
          "prismlauncher.cachix.org-1:9/n/FGyABA2jLUVfY+DEp4hKds/rwO+SCOtbOkDzd+c="
        ];

        trusted-users = [
          "root"
          "@wheel"
        ];
      };

      # Lets prebuilt (FHS) binaries run (needed for Bottles / Wine runners)
      programs.nix-ld.enable = true;
    };

  den.aspects.nixd.homeManager = { pkgs, ... }: {
    # Nix language server for Zed (features/apps/zed.nix points at this binary).
    home.packages = [ pkgs.nixd ];
  };

  den.aspects.nixfmt.homeManager = { pkgs, ... }: {
    # Formatter available on PATH for editor and manual runs.
    home.packages = [ pkgs.nixfmt ];
  };

  den.aspects.nms.homeManager = { pkgs, ... }: {
    # no more secrets: the Sneakers decryption effect.
    home.packages = [ pkgs.nms ];
  };
}
