{ ... }:
{
  den.users.antelarity = {
    fullName = "antelarity";
    secretsFile = ./secrets.yaml;
    locale = "ru_RU.UTF-8";
    timeZone = "Europe/Moscow";
    polzaBaseUrl = "https://polza.ai/api/v1";

    nihil = {
      language = "en";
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

      nilo.enable = true;
    };
  };
}
