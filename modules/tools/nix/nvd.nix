{ ... }:
{
  flake.aspects.nvd.homeManager = { pkgs, ... }: {
    # nix version diff, wired into nh's output.
    home.packages = [ pkgs.nvd ];
  };
}
