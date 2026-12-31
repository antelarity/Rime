{ inputs, lib, ... }:
{
  imports = [ inputs.git-hooks-nix.flakeModule ];

  flake-file.inputs = {
    git-hooks-nix = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    determinate = {
      url = "github:DeterminateSystems/determinate";
      # determinate normally skips the nixpkgs follows to avoid cache misses
      # follow nixpkgs here to avoid flakehub
      inputs.nixpkgs.follows = "nixpkgs";
    };

    iets = {
      # #933 adds nix eval --apply which colmena needs; move to a release tag when cut
      url = "github:numtide/iets/d694b8524636cd7097a81709541d2d13e635d905";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  # flake-file nested inputs only support follows, so inject determinate's source override here
  flake-file.preProcess =
    inputs:
    inputs
    // {
      determinate = inputs.determinate // {
        inputs = (inputs.determinate.inputs or { }) // {
          nix = {
            url = "github:DeterminateSystems/nix-src";
            inputs = {
              nixpkgs.url = "github:NixOS/nixpkgs/f68407657ad294471eb4b2e65d193df26edf729f";
              flake-parts.follows = "flake-parts";
              git-hooks-nix.follows = "git-hooks-nix";
            };
          };
        };
      };
    };

  den.aspects.tools.development.nix.nixos =
    { lib, pkgs, ... }:
    let
      # experimental: evaluate with iets while determinate nix stays the daemon and fallback; remove if colmena or eval drifts
      ietsPackage = inputs.iets.packages.${pkgs.stdenv.system}.default;
      determinateNix = inputs.determinate.inputs.nix.packages.${pkgs.stdenv.system}.default;
      nixPackage = inputs.iets.lib.mkClassic pkgs ietsPackage determinateNix;
    in
    {
      imports = [
        inputs.determinate.nixosModules.default
        inputs.iets.nixosModules.default
      ];
      determinate.enable = true;

      iets = {
        package = ietsPackage;
        classic = {
          enable = true;
          nix = determinateNix;
        };
      };

      # both modules define nix.package; prefer the iets classic wrapper over determinate's client
      nix.package = lib.mkForce nixPackage;

      # determinate-nixd hardcodes cnsa and provenance; iets falls back on experimental features it lacks
      environment.etc."xdg/nix/nix.conf".text = "experimental-features = nix-command flakes\n";

      nixpkgs.config.allowUnfree = true;

      # drop package docs, info pages, man pages, and the nixos manual
      documentation.enable = false;

      nix.settings = {
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        # avoid copying flakes into the store until they are used
        lazy-trees = true;
        # evaluate nix expressions across all cpu cores
        eval-cores = 0;
        auto-optimise-store = true;

        max-jobs = "auto";
        cores = 0;

        fallback = true;
        connect-timeout = 5;
        stalled-download-timeout = 15;
        download-attempts = 2;

        # colmena evaluates the edited tree during development; suppress the dirty-tree warning
        "warn-dirty" = false;

        # tvix.store is not a binary cache; garnix.io does not resolve from this network
        substituters = lib.mkForce [
          "https://cache.nixos.org"
          "https://attic.alexavr.ru/nix4ever"
          "https://cache.nixos-cuda.org"
          "https://nix-community.cachix.org"
          "https://cache.numtide.com"
          "https://prismlauncher.cachix.org"
        ];

        trusted-public-keys = lib.mkForce [
          "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
          "nix4ever:80hqr3jCMJAAeU3WvdR7nZpYNyZcaduRwkGkiwOfq8g="
          "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          "cache.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
          "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
          "prismlauncher.cachix.org-1:9/n/FGyABA2jLUVfY+DEp4hKds/rwO+SCOtbOkDzd+c="
        ];
      };

      programs.ccache.enable = true;
      programs.nix-ld.enable = true;

      nix.gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 14d";
      };
    };

  perSystem = { config, ... }: {
    pre-commit = {
      check.enable = false;

      settings.hooks = {
        nixfmt.enable = true;
        nixf-diagnose.enable = true;

        colmena-build = {
          enable = true;
          name = "colmena build";
          package = config.packages.colmena-iets;
          entry = "${lib.getExe config.packages.colmena-iets} build";
          pass_filenames = false;
          always_run = true;
        };
      };
    };

    devShells.default = config.pre-commit.devShell;
  };
}
