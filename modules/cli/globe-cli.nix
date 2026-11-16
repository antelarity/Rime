{ ... }:
{
  flake.aspects.globe-cli.homeManager = { pkgs, ... }: {
    # Binary is `globe`.
    home.packages = [ pkgs.globe-cli ];
  };
}
