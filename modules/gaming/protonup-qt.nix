{ ... }:
{
  den.aspects.protonup-qt.homeManager = { pkgs, ... }: {
    # Qt6 front-end that downloads GE-Proton builds into Bottles' runners
    # directory.
    home.packages = [ pkgs.protonup-qt ];
  };
}
