{ den, ... }:
{
  den.schema.host.imports = [
    ({ lib, ... }: {
      options.primaryUser = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Username that owns the host session and host-scoped secrets.";
      };
    })
  ];

  den.schema.user.imports = [
    ({ lib, ... }: {
      options = {
        fullName = lib.mkOption {
          type = lib.types.str;
          default = "";
          description = "Full name for the user account and display.";
        };

        locale = lib.mkOption {
          type = lib.types.str;
          default = "en_US.UTF-8";
          description = "Locale for the user's session environment.";
        };

        defaultLocale = lib.mkOption {
          type = lib.types.str;
          default = "en_US.UTF-8";
          description = "System default locale for messages and fallback categories.";
        };

        timeZone = lib.mkOption {
          type = lib.types.str;
          default = "UTC";
          description = "Time zone for the user and Nihil.";
        };

        polzaBaseUrl = lib.mkOption {
          type = lib.types.str;
          default = "https://polza.ai/api/v1";
          description = "Base URL for the Polza API.";
        };
      };
    })
  ];

  den.aspects.core.user-profile = {
    nixos =
      { host, lib, ... }:
      let
        primaryUser = host.primaryUser;
        primary = if primaryUser == null then null else host.users.${primaryUser};
      in
      {
        users.users = lib.mapAttrs (
          _: user:
          lib.optionalAttrs (user.fullName != "") {
            description = user.fullName;
          }
        ) host.users;
      }
      // lib.optionalAttrs (primary != null) {
        environment.sessionVariables.POLZA_BASE_URL = primary.polzaBaseUrl;

        i18n.defaultLocale = primary.defaultLocale;

        i18n.extraLocaleSettings = lib.genAttrs [
          "LC_ADDRESS"
          "LC_IDENTIFICATION"
          "LC_MEASUREMENT"
          "LC_MONETARY"
          "LC_NAME"
          "LC_NUMERIC"
          "LC_PAPER"
          "LC_TELEPHONE"
          "LC_TIME"
        ] (_: primary.locale);

        time.timeZone = primary.timeZone;
      };
  };
}
