{ ... }:
{
  flake.aspects.globe-cli.homeManager = { pkgs, ... }: {
    # Interactive ASCII globe; the binary is `globe`.
    home.packages = [ pkgs.globe-cli ];
  };
}
