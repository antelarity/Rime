{ ... }:
{
  den.aspects.nix-tools.nixos =
    { lib, pkgs, ... }:
    {
      nixpkgs.config.allowUnfree = true;

      # Lix instead of CppNix: same CLI and flake support, faster evaluator
      nix.package = pkgs.lix;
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
          "https://nix-community.cachix.org"
          "https://cache.numtide.com"
          "https://prismlauncher.cachix.org"
        ];
        trusted-public-keys = lib.mkForce [
          "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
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
}
