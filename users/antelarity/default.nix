{ den, ... }:
{
  # The aspect name matches the user entry in hosts/rime/default.nix.
  den.aspects.antelarity = {
    includes = [
      den.batteries.define-user
      den.batteries.primary-user
      (den.batteries.user-shell "zsh")
      # Project the host's homeManager aspects to this user.
      den.batteries.host-aspects
    ];

    user.description = "antelarity";
    user.extraGroups = [ "seat" ];

    nixos.userSpecs.antelarity = {
      secretsFile = ./secrets.yaml;
      locale = "ru_RU.UTF-8";
      timeZone = "Europe/Moscow";
      polzaBaseUrl = "https://polza.ai/api/v1";

      nihil.settings = {
        language = "en";
        locale = "en_US.UTF-8";
        clipboard = 8;

        # Nihil defaults Terminal to SUPER + Super_L, which fires on SUPER press. Use literal keys instead.
        programs = [
          {
            name = "Terminal";
            exec = "kitty";
            keys = "SUPER + Return";
          }
          {
            name = "Files";
            exec = "thunar";
            keys = "SUPER + E";
          }
          {
            name = "Zen";
            exec = "zen-beta";
            keys = "SUPER + B";
          }
        ];
        binds.screenshot = "SUPER + SHIFT + S";
      };

      nihil.nilo = {
        enable = true;
        # Nilo's 16384-token default overflows on long runs.
        contextLength = 32768;
      };
    };
  };
}
