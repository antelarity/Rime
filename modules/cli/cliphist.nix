{ ... }:
{
  flake.aspects.cliphist.homeManager = { pkgs, ... }: {
    # Clipboard history backend for niri's clipboard bindings.
    home.packages = [ pkgs.cliphist ];
  };
}
