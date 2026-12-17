{ ... }:
{
  den.aspects.cliphist.homeManager = { pkgs, ... }: {
    # Clipboard history backend for Nihil's clipboard history.
    home.packages = [ pkgs.cliphist ];
  };
}
