{ ... }:
{
  den.aspects.bottles.homeManager = { pkgs, ... }: {
    # Native (not Flatpak) so it follows the system GTK theme; the unsupported-
    # environment popup is silenced, since only the Flatpak sandbox is upstream-
    # supported.
    home.packages = [
      (pkgs.bottles.override { removeWarningPopup = true; })
    ];
  };
}
