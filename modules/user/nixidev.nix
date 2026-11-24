{ config, lib, den, ... }:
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
      name = "nixidev";
      home = "/home/nixidev";
    };
  };

  # The user aspect is named after the user: den.hosts.<system>.<host>.users.<user>
  # resolves this. Den's batteries reproduce the old users.users entry
  # (isNormalUser, wheel/networkmanager via primary-user, zsh shell).
  config.den.aspects.nixidev = {
    includes = [
      den.batteries.define-user
      den.batteries.primary-user
      (den.batteries.user-shell "zsh")
    ];

    user.description = config.identity.name;
    user.extraGroups = [ "seat" ];

    homeManager = {
      home.username = config.identity.name;
      home.homeDirectory = config.identity.home;
      home.stateVersion = "26.05";

      programs.home-manager.enable = true;
    };
  };
}
