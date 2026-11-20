{ config, inputs, ... }:
let
  identity = config.identity;
in
{
  flake.aspects.secrets = {
    nixos = {
      imports = [ inputs.sops-nix.nixosModules.sops ];

      sops = {
        defaultSopsFile = ../../secrets.yaml;
        age.keyFile = "${identity.home}/.config/sops/age/keys.txt";
        secrets."polza_api_key" = { };
        # MTProto secret for tg-ws-proxy (modules/system/network/tg-ws-proxy.nix).
        secrets."tg_ws_proxy_secret" = { };
      };
    };

    homeManager = { config, ... }: {
      imports = [ inputs.sops-nix.homeManagerModules.sops ];

      sops = {
        defaultSopsFile = ../../secrets.yaml;
        age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
        secrets."polza_api_key" = { };
      };
    };
  };

  flake-file.inputs.sops-nix = {
    url = "github:Mic92/sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
