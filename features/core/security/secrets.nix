{ den, inputs, ... }:
{
  flake-file.inputs.sops-nix = {
    url = "github:Mic92/sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.schema.host.imports = [
    ({ lib, ... }: {
      options.secretsFile = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Encrypted sops file holding this host's secrets.";
      };
    })
  ];

  den.schema.user.imports = [
    ({ lib, ... }: {
      options.secretsFile = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Encrypted sops file holding this user's secrets.";
      };
    })
  ];

  den.aspects.core.security.secrets = {
    nixos =
      {
        config,
        host,
        lib,
        ...
      }:
      let
        primaryHome =
          if host.primaryUser == null then null else config.users.users.${host.primaryUser}.home;
      in
      {
        imports = [ inputs.sops-nix.nixosModules.sops ];

        sops = lib.mkIf (host.secretsFile != null) (
          {
            defaultSopsFile = host.secretsFile;
          }
          // lib.optionalAttrs (primaryHome != null) {
            age.keyFile = "${primaryHome}/.config/sops/age/keys.txt";
          }
          // lib.optionalAttrs (host.primaryUser != null) {
            secrets.primary_user_password_hash.neededForUsers = true;
          }
        );

        users.users = lib.optionalAttrs (host.secretsFile != null && host.primaryUser != null) {
          ${host.primaryUser}.hashedPasswordFile =
            config.sops.secrets.primary_user_password_hash.path;
        };
      };

    homeManager =
      {
        config,
        lib,
        user,
        ...
      }:
      {
        imports = [ inputs.sops-nix.homeManagerModules.sops ];

        sops = lib.mkIf (user.secretsFile != null) {
          age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
          defaultSopsFile = user.secretsFile;
        };
      };
  };
}
