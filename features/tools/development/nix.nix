{ inputs, ... }:
{
  den.aspects.colmena.homeManager = { pkgs, ... }: {
    # Deployment CLI for hive.nix; same nixpkgs pin as the hive's meta.nixpkgs.
    home.packages = [ pkgs.colmena ];
  };

  den.aspects.nix.nixos =
    { lib, pkgs, ... }:
    {
      # Determinate Nix is wired through its flake module, but disabled here:
      # its hosts are unreachable from this network. Flip determinate.enable
      # and drop nix.package once they are reachable.
      imports = [ inputs.determinate.nixosModules.default ];
      determinate.enable = false;
      nix.package = pkgs.nix;

      nixpkgs.config.allowUnfree = true;

      nix.settings = {
        experimental-features = [ "nix-command" "flakes" ];
        auto-optimise-store = true;

        max-jobs = "auto";
        cores = 0;

        fallback = true;
        connect-timeout = 5;
        stalled-download-timeout = 15;
        download-attempts = 2;

        substituters = lib.mkForce [
          "https://cache.nixos.org"
          "https://attic.alexavr.ru/nix4ever"
          "https://attic.infra.nm101.ru/nm101-infra"
          "https://nixos.snix.store"
          "https://nixos.tvix.store"
          "https://cache.garnix.io"
          "https://cache.nixos-cuda.org"
          "https://nix-community.cachix.org"
          "https://cache.numtide.com"
          "https://prismlauncher.cachix.org"
        ];

        trusted-public-keys = lib.mkForce [
          "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
          "nix4ever:80hqr3jCMJAAeU3WvdR7nZpYNyZcaduRwkGkiwOfq8g="
          "nm101-infra:vtazhGaP0wiWmkCmJkred8t+pditNuDd4rjyfNiCzXI="
          "cache.garnix.io:CTFPyKSLcx5RMJKfLo5EEPUObbA78b0YQ2DTCJXqr9g="
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
          "cache.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
          "prismlauncher.cachix.org-1:9/n/FGyABA2jLUVfY+DEp4hKds/rwO+SCOtbOkDzd+c="
        ];
      };

      programs.ccache.enable = true;
      programs.nix-ld.enable = true;
    };

  den.aspects.nixd.homeManager = { pkgs, ... }: {
    # Nix language server for Zed (features/apps/zed.nix points at this binary).
    home.packages = [ pkgs.nixd ];
  };

  den.aspects.nixfmt.homeManager = { pkgs, ... }: {
    # Formatter available on PATH for Zed and manual runs.
    home.packages = [ pkgs.nixfmt ];
  };
}
