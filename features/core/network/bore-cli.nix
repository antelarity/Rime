{ ... }:
{
  den.aspects.core.network.bore-cli.nixos = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.bore-cli ];
  };
}
