{ ... }:
{
  flake.aspects.bore-cli.nixos = { pkgs, ... }: {
    # Expose a local TCP port on a public relay (`bore local <port> --to bore.pub`).
    environment.systemPackages = [ pkgs.bore-cli ];
  };
}
