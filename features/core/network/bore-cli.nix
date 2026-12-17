{ ... }:
{
  den.aspects.bore-cli.nixos = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.bore-cli ];
  };
}
