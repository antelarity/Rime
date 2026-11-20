{ ... }:
{
  flake.aspects.pipes.homeManager = { pkgs, ... }: {
    # Binary is `pipes.sh`.
    home.packages = [ pkgs.pipes ];
  };
}
