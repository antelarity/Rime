{ pkgs, ... }:
{
  # Bottles brings its own Wine/Proton runners, so it needs the 32-bit graphics
  # stack and nix-ld that configuration.nix enables. It is native rather than
  # Flatpak so it reads ~/.config/gtk-4.0/ and picks up the Matugen palette.
  #
  # ProtonUp-Qt is the Qt6 front-end that downloads GE-Proton builds into
  # Bottles' runners directory, so Qt theming is covered by theming.nix.
  #
  # The popup about an unsupported environment is upstream warning that only
  # the Flatpak sandbox is supported. Native is an intentional tradeoff here,
  # so silence it and report any real bug to nixpkgs instead.
  home.packages = [
    (pkgs.bottles.override { removeWarningPopup = true; })
    pkgs.protonup-qt
  ];
}
