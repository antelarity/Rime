{ ... }:
{
  flake.aspects.secrets = {
    nixos = { inputs, user, ... }: {
      imports = [ inputs.sops-nix.nixosModules.sops ];

      sops = {
        defaultSopsFile = ../../secrets.yaml;
        age.keyFile = "${user.home}/.config/sops/age/keys.txt";
        secrets."polza_api_key" = { };
        # MTProto secret for tg-ws-proxy (modules/system/tg-ws-proxy.nix).
        secrets."tg_ws_proxy_secret" = { };
      };
    };

    homeManager = { config, inputs, ... }: {
      imports = [ inputs.sops-nix.homeManagerModules.sops ];

      sops = {
        defaultSopsFile = ../../secrets.yaml;
        age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
        secrets."polza_api_key" = { };
      };
    };
  };
}
