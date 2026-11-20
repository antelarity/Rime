{ ... }:
{
  flake.aspects.nix-output-monitor.homeManager = { pkgs, ... }: {
    # `nom` build output, used through nh.
    home.packages = [ pkgs.nix-output-monitor ];
  };
}
