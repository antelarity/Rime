{
  config,
  inputs,
  lib,
  ...
}:
let
  hostSecretsFile = config.secretsFile;
in
{
  # Each host points secretsFile at its own encrypted host-level secrets.
  options.secretsFile = lib.mkOption {
    type = lib.types.path;
    description = "Encrypted sops file holding this host's secrets.";
  };

  config = {
    den.aspects.core.security.secrets = {
      nixos =
        { config, ... }:
        let
          userName = lib.head (builtins.attrNames config.userSpecs);
          userSpec = config.userSpecs.${userName};
        in
        {
          imports = [ inputs.sops-nix.nixosModules.sops ];

          sops = {
            defaultSopsFile = hostSecretsFile;
            age.keyFile = "${userSpec.home}/.config/sops/age/keys.txt";
            secrets = {
              # MTProto secret for tg-ws-proxy.
              "tg_ws_proxy_secret" = { };
            }
            // lib.optionalAttrs (userSpec.secretsFile != null) {
              "polza_api_key" = {
                sopsFile = userSpec.secretsFile;
              };
            };
          };
        };

      homeManager =
        { config, osConfig, ... }:
        let
          userSpec = osConfig.userSpecs.${config.home.username};
        in
        {
          imports = [ inputs.sops-nix.homeManagerModules.sops ];

          sops = {
            age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
          }
          // lib.optionalAttrs (userSpec.secretsFile != null) {
            defaultSopsFile = userSpec.secretsFile;
            secrets = {
              "polza_api_key" = { };
              "blancvpn_subscription_url" = { };
            };
          };
        };
    };
  };
}
