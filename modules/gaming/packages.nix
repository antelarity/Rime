{ ... }:
{
  den.aspects.bottles.homeManager = { pkgs, ... }: {
    # Native (not Flatpak) so it picks up the Matugen palette; the unsupported-
    # environment popup is silenced, since only the Flatpak sandbox is upstream-
    # supported.
    home.packages = [
      (pkgs.bottles.override { removeWarningPopup = true; })
    ];
  };

  den.aspects.protonup-qt.homeManager = { pkgs, ... }: {
    # Qt6 front-end that downloads GE-Proton builds into Bottles' runners
    # directory, so its theming comes from desktop/theme/theming.nix.
    home.packages = [ pkgs.protonup-qt ];
  };
}
