{ config, ... }:
{
  flake.aspects.nix.nixos = { pkgs, ... }: {
    nixpkgs.config.allowUnfree = true;

    # Lix instead of CppNix: same CLI and flake support, faster evaluator.
    nix.package = pkgs.lix;
    nix.settings.experimental-features = [ "nix-command" "flakes" ];
    nix.settings.auto-optimise-store = true;

    # Lets prebuilt (FHS) binaries run; Bottles and its Wine runners rely on it.
    programs.nix-ld.enable = true;

    programs.nh = {
      enable = true;
      clean.enable = true;
      clean.extraArgs = "--keep-since 4d --keep 3";
      flake = "${config.identity.home}/Nix";
    };
  };
}
