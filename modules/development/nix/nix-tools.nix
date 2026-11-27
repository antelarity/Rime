{ ... }:
{
  den.aspects.nix-tools.nixos = { lib, pkgs, ... }: {
    nixpkgs.config.allowUnfree = true;

    # Lix instead of CppNix: same CLI and flake support, faster evaluator.
    nix.package = pkgs.lix;
    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;

      # Local builds use every core; the defaults serialize derivations.
      max-jobs = "auto";
      cores = 0;

      # Community caches. cache.nixos.org must stay first; a key is required
      # for substitution.
      substituters = lib.mkForce [
        "https://cache.nixos.org"
        "https://nix-community.cachix.org"
        "https://cache.garnix.io"
        "https://cache.numtide.com"
        "https://nixpkgs-wayland.cachix.org"
        "https://cuda-maintainers.cachix.org"
        "https://hyprland.cachix.org"
        "https://devenv.cachix.org"
        "https://prismlauncher.cachix.org"
      ];
      trusted-public-keys = lib.mkForce [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "cache.garnix.io-1:CTBMODpY0zT/A5S6/aE9MQSKL4upTPTDMb/m7fjv6k6jw="
        "cache.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        "nixpkgs-wayland.cachix.org-1:3lwxaILxMRkVhehr5StQprHdEo4IrEKlrmGojtMc888="
        "cuda-maintainers.cachix.org-1:0dq3bujKpuEPMCX6U4WylrUDZ9JyUG0VpVZa7CNfq5E="
        "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
        "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9LYHouzU="
        "prismlauncher.cachix.org-1:9/nOF7A0Z+mdE73o7UPefvx8m0XUEodWUMGou19riJNI="
      ];

      # Wheel may add substituters or remote builders without sudo.
      trusted-users = [
        "root"
        "@wheel"
      ];
    };

    # Lets prebuilt (FHS) binaries run; Bottles and its Wine runners rely on it.
    programs.nix-ld.enable = true;
  };
}
