{ ... }:
{
  flake.aspects.nix.nixos = { user, ... }: {
    nixpkgs.config.allowUnfree = true;
    nix.settings.experimental-features = [ "nix-command" "flakes" ];
    nix.settings.auto-optimise-store = true;

    # Lets prebuilt (FHS) binaries run; Bottles and its Wine runners rely on it.
    programs.nix-ld.enable = true;

    programs.nh = {
      enable = true;
      clean.enable = true;
      clean.extraArgs = "--keep-since 4d --keep 3";
      flake = "${user.home}/Nix";
    };
  };
}
