{ inputs, ... }:
{
  den.aspects.colmena.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.colmena ];
  };

  den.aspects.nix.nixos =
    { lib, pkgs, ... }:
    {
      # Determinate's hosts are unreachable from this network. Disable it and use pkgs.nix until they are reachable.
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

        # Colmena evaluates the edited tree during development. Suppress the dirty-tree warning.
        "warn-dirty" = false;

        # tvix.store is not a binary cache. garnix.io does not resolve from this network.
        substituters = lib.mkForce [
          "https://cache.nixos.org"
          "https://attic.alexavr.ru/nix4ever"
          "https://attic.infra.nm101.ru/nm101-infra"
          "https://nixos.snix.store"
          "https://cache.nixos-cuda.org"
          "https://nix-community.cachix.org"
          "https://cache.numtide.com"
          "https://prismlauncher.cachix.org"
        ];

        trusted-public-keys = lib.mkForce [
          "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
          "nix4ever:80hqr3jCMJAAeU3WvdR7nZpYNyZcaduRwkGkiwOfq8g="
          "nm101-infra:vtazhGaP0wiWmkCmJkred8t+pditNuDd4rjyfNiCzXI="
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
    home.packages = [ pkgs.nixd ];
  };

  den.aspects.nixfmt.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.nixfmt ];
  };
}
