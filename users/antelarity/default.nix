{ den, ... }:
{
  den.users.antelarity = {
    fullName = "antelarity";
    secretsFile = ./secrets.yaml;
    locale = "ru_RU.UTF-8";
    timeZone = "Europe/Moscow";
    polzaBaseUrl = "https://polza.ai/api/v1";

    nihil.settings = {
      language = "en";
      locale = "en_US.UTF-8";
      clipboard = 8;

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
    };
  };

  # the aspect name matches the user entity and host membership in hosts/rime/default.nix.
  den.aspects.antelarity = {
    includes = [
      den.batteries.primary-user
      (den.batteries.user-shell "zsh")
      # host-aspects is a user-side opt-in, so it cannot move to the host aspect.
      den.batteries.host-aspects
    ];

  };
}
