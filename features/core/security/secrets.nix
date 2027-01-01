{ inputs, ... }:
{
  flake-file.inputs.sops-nix = {
    url = "github:Mic92/sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.schema.host.imports = [
    ({ lib, ... }: {
      options = {
        secretsFile = lib.mkOption {
          type = lib.types.nullOr lib.types.path;
          default = null;
          description = "Encrypted sops file holding this host's secrets.";
        };

        secretsAgeKeyFile = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "Age key file the host uses to decrypt sops secrets.";
        };
      };
    })
  ];

  den.schema.user.imports = [
    ({ lib, ... }: {
      options = {
        secretsFile = lib.mkOption {
          type = lib.types.nullOr lib.types.path;
          default = null;
          description = "Encrypted sops file holding this user's secrets.";
        };

        passwordFile = lib.mkOption {
          type = lib.types.nullOr lib.types.path;
          default = null;
          description = "Encrypted sops file holding this user's password hash.";
        };

        passwordHashSecret = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "Key in the user password sops file holding this user's password hash.";
        };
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
        usersWithPassword = lib.filterAttrs (_: user: user.passwordHashSecret != null) host.users;

        passwordSecrets = lib.mapAttrs' (
          name: user:
          lib.nameValuePair "password_hash_${name}" {
            key = user.passwordHashSecret;
            neededForUsers = true;
            sopsFile = user.passwordFile;
          }
        ) usersWithPassword;
      in
      {
        imports = [ inputs.sops-nix.nixosModules.sops ];

        assertions = [
          {
            assertion = lib.all (user: user.passwordFile != null) (lib.attrValues usersWithPassword);
            message = "user passwordHashSecret requires passwordFile";
          }
        ];

        sops =
          lib.optionalAttrs (host.secretsFile != null) {
            defaultSopsFile = host.secretsFile;
          }
          // lib.optionalAttrs (host.secretsAgeKeyFile != null) {
            age.keyFile = host.secretsAgeKeyFile;
          }
          // lib.optionalAttrs (passwordSecrets != { }) {
            secrets = passwordSecrets;
          };

        users.users = lib.mapAttrs' (
          name: _:
          lib.nameValuePair name {
            hashedPasswordFile = config.sops.secrets."password_hash_${name}".path;
          }
        ) usersWithPassword;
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
