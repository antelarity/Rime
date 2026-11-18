{ config, lib, ... }:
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

  config = {
    flake.aspects.user = {
      nixos = { pkgs, ... }: {
        users.users.${config.identity.name} = {
          isNormalUser = true;
          description = config.identity.name;
          extraGroups = [ "networkmanager" "wheel" "seat" ];
          shell = pkgs.zsh;
        };
      };

      homeManager = {
        home.username = config.identity.name;
        home.homeDirectory = config.identity.home;
        home.stateVersion = "26.05";

        programs.home-manager.enable = true;
      };
    };
  };
}
