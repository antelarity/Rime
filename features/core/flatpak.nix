{ ... }:
{
  den.aspects.flatpak.nixos = { ... }: {
    # Sober (Roblox) ships only as a Flatpak; gaming/sober.nix installs it and
    # wires the launch path.
    services.flatpak.enable = true;
  };
}
