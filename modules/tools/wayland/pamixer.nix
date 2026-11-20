{ ... }:
{
  flake.aspects.pamixer.homeManager = { pkgs, ... }: {
    # Pulse volume control used by the niri media binds.
    home.packages = [ pkgs.pamixer ];
  };
}
