{
  config,
  inputs,
  lib,
  ...
}:
let
  secretsFile = config.secretsFile;
in
{
  # Each host points secretsFile at its own encrypted file. Secret values stay out of features/.
  options.secretsFile = lib.mkOption {
    type = lib.types.path;
    description = "Encrypted sops file holding this host's secrets.";
  };

  config = {
    den.aspects.secrets = {
      nixos =
        { config, ... }:
        let
          userName = lib.head (builtins.attrNames config.userSpecs);
          userSpec = config.userSpecs.${userName};
        in
        {
          imports = [ inputs.sops-nix.nixosModules.sops ];

          sops = {
            defaultSopsFile = secretsFile;
            age.keyFile = "${userSpec.home}/.config/sops/age/keys.txt";
            secrets."polza_api_key" = { };
            # MTProto secret for tg-ws-proxy.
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
