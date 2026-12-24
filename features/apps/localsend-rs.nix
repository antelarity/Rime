{ ... }:
{
  den.aspects.apps.localsend-rs = {
    nixos = {
      # Keep LocalSend protocol ports open (TCP for transfer, UDP for discovery).
      networking.firewall = {
        allowedTCPPorts = [ 53317 ];
        allowedUDPPorts = [ 53317 ];
      };
    };

    homeManager = { pkgs, ... }:
      let
        localsend-rs = pkgs.rustPlatform.buildRustPackage {
          pname = "localsend-rs";
          version = "0.1.0";

          src = pkgs.fetchFromGitHub {
            owner = "CrossCopy";
            repo = "localsend-rs";
            rev = "main";
            hash = "sha256-o3qcDwMVyKqB2+LFqpb6nwUpvVRjc6gNJnS4vgdZvds=";
          };

          cargoHash = "sha256-q0B9DFwgvalUFQKoit/nFgCPV3/vokiMhrnogQzO93g=";
          buildFeatures = [ "tui" ];
          doCheck = false;
        };
      in
      {
        home.packages = [ localsend-rs ];
      };
  };
}
