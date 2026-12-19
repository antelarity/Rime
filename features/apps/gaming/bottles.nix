{ ... }:
{
  den.aspects.apps.gaming.bottles.homeManager = { pkgs, ... }: {
    # Use the native package so it follows the system GTK theme.
    # Silence the unsupported-environment popup. Upstream supports only the Flatpak sandbox.
    home.packages = [
      (pkgs.bottles.override { removeWarningPopup = true; })
    ];
  };
}
