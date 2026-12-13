{
  config,
  lib,
  den,
  ...
}:
{
  # Identity is stated once, here. Every other module derives from it, so
  # changing the user or the home path is a one-line edit.
  options.identity = lib.mkOption {
    type = lib.types.submodule {
      options = {
        name = lib.mkOption { type = lib.types.str; };
        home = lib.mkOption { type = lib.types.str; };
      };
    };
    default = {
      name = "antelarity";
      home = "/home/antelarity";
    };
  };

  # The user aspect is named after the user: den.hosts.<system>.<host>.users.<user>
  # resolves this. Den's batteries provide the normal-user entry, groups, and
  # zsh shell.
  config.den.aspects.antelarity = {
    includes = [
      den.batteries.define-user
      den.batteries.primary-user
      (den.batteries.user-shell "zsh")
    ];

    user.description = config.identity.name;
    user.extraGroups = [ "seat" ];

    # User-specific Nihil settings; feature defaults live in
    # features/desktop/nihil.nix and host settings in hosts/rime/default.nix.
    nixos =
      { lib, ... }:
      {
        nihil.settings = lib.mkMerge [
          {
            user = {
              name = "antelarity";
              fullName = "antelarity";
            };
            language = "en";
            locale = "en_US.UTF-8";
            timeZone = "Europe/Moscow";
          }
        ];
      };

    homeManager = {
      home.username = config.identity.name;
      home.homeDirectory = config.identity.home;
      home.stateVersion = "26.05";

      programs.home-manager.enable = true;
    };
  };
}
