{
  den.aspects.core.user-spec = {
    nixos =
      { config, lib, ... }:
      let
        userSpecs = config.userSpecs;
        primaryUser = lib.head (lib.attrNames userSpecs);
        spec = userSpecs.${primaryUser};
      in
      lib.mkIf (userSpecs != { }) {
        environment.sessionVariables.POLZA_BASE_URL = spec.polzaBaseUrl;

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
        ] (_: spec.locale);

        time.timeZone = spec.timeZone;

        users.users = lib.mapAttrs (_: user: {
          description = lib.mkForce user.description;
        }) userSpecs;
      };

    homeManager =
      { config, osConfig, ... }:
      let
        userSpec = osConfig.userSpecs.${config.home.username};
      in
      {
        home.homeDirectory = userSpec.home;
        home.stateVersion = "26.05";

        programs.home-manager.enable = true;
      };
  };
}
