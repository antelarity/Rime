{ ... }:
{
  den.aspects.apps.jocalsend = {
    nixos = {
      # Keep LocalSend protocol ports open (TCP for transfer, UDP for discovery).
      networking.firewall = {
        allowedTCPPorts = [ 53317 ];
        allowedUDPPorts = [ 53317 ];
      };
    };

    homeManager = { pkgs, ... }: {
      home.packages = [ pkgs.jocalsend ];
    };
  };
}
