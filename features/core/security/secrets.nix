{
  config,
  inputs,
  lib,
  ...
}:
let
  identity = config.identity;
  secretsFile = config.secretsFile;
in
{
  # Each host points this at its own encrypted file; secrets never live in
  # features/, so friends' keys and values stay isolated per machine.
  options.secretsFile = lib.mkOption {
    type = lib.types.path;
    description = "Encrypted sops file holding this host's secrets.";
  };

  config = {
    den.aspects.secrets = {
      nixos = { ... }: {
        imports = [ inputs.sops-nix.nixosModules.sops ];

        sops = {
          defaultSopsFile = secretsFile;
          age.keyFile = "${identity.home}/.config/sops/age/keys.txt";
          secrets."polza_api_key" = { };
          # MTProto secret for tg-ws-proxy (features/core/network/tg-ws-proxy.nix).
          secrets."tg_ws_proxy_secret" = { };
        };
      };

      homeManager = { config, ... }: {
        imports = [ inputs.sops-nix.homeManagerModules.sops ];

        sops = {
          defaultSopsFile = secretsFile;
          age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
          secrets."polza_api_key" = { };
        };
      };
    };
  };
}
