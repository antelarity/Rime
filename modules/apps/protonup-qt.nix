{ ... }:
{
  flake.aspects.protonup-qt.homeManager = { pkgs, ... }: {
    # Qt6 front-end that downloads GE-Proton builds into Bottles' runners
    # directory, so its theming comes from desktop/theming.nix.
    home.packages = [ pkgs.protonup-qt ];
  };
}
