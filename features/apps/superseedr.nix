{ ... }:
{
  den.aspects.apps.superseedr = {
    nixos = {
      # superseedr listens on 6681/tcp and 6681/udp by default.
      networking.firewall = {
        allowedTCPPorts = [ 6681 ];
        allowedUDPPorts = [ 6681 ];
      };
    };

    homeManager =
      { pkgs, ... }:
      let
        superseedr = pkgs.rustPlatform.buildRustPackage {
          pname = "superseedr";
          version = "1.0.18";

          src = pkgs.fetchFromGitHub {
            owner = "Jagalite";
            repo = "superseedr";
            rev = "v1.0.18";
            hash = "sha256-OUW24/VpP3BHYwoVuA837rtQegJGV8d5EsJvDsJTqLQ=";
          };

          cargoHash = "sha256-nSf+UZ+NVSRxAIuO5h/i/ZnIJFgrxtE9JV+bbCqh/xw=";

          nativeBuildInputs = [
            pkgs.cmake
            pkgs.pkg-config
          ];

          # nixpkgs forces aws_lc_sys_use_system, so link the packaged aws-lc.
          buildInputs = [ pkgs.aws-lc ];

          doCheck = false;
        };
      in
      {
        home.packages = [ superseedr ];
      };
  };
}
