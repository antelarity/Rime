{ ... }:
{
  den.aspects.core.network.bore-cli.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.bore-cli ];
  };
}
