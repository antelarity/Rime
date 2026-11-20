{ ... }:
{
  flake.aspects.flatpak.nixos = { ... }: {
    # Sober (Roblox) ships only as a Flatpak; games/sober.nix installs it and
    # wires the launch path.
    services.flatpak.enable = true;
  };
}
