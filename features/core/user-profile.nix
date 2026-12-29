{ den, ... }:
{
  den.schema.host.imports = [
    ({ lib, ... }: {
      options = {
        defaultLocale = lib.mkOption {
          type = lib.types.str;
          default = "en_US.UTF-8";
          description = "System default locale for messages and fallback categories.";
        };

        locale = lib.mkOption {
          type = lib.types.str;
          default = "en_US.UTF-8";
          description = "Locale for the host's regional format categories.";
        };

        timeZone = lib.mkOption {
          type = lib.types.str;
          default = "UTC";
          description = "Host time zone.";
        };

        polzaBaseUrl = lib.mkOption {
          type = lib.types.str;
          default = "https://polza.ai/api/v1";
          description = "Base URL for the Polza API.";
        };
      };
    })
  ];

  den.schema.user.imports = [
    ({ lib, ... }: {
      options.fullName = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Full name for the user account and display.";
      };
    })
  ];

  den.aspects.core.user-profile.nixos =
    { host, lib, ... }:
    {
      users.users = lib.mapAttrs (
        _: user:
        lib.optionalAttrs (user.fullName != "") {
          description = user.fullName;
        }
      ) host.users;

      environment.sessionVariables.POLZA_BASE_URL = host.polzaBaseUrl;

      i18n.defaultLocale = host.defaultLocale;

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
      ] (_: host.locale);

      time.timeZone = host.timeZone;
    };
}
