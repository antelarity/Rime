{ ... }:
{
  flake.aspects.user = {
    nixos = { pkgs, user, ... }: {
      users.users.${user.name} = {
        isNormalUser = true;
        description = user.name;
        extraGroups = [ "networkmanager" "wheel" "seat" ];
        shell = pkgs.zsh;
      };
    };

    homeManager = { user, ... }: {
      home.username = user.name;
      home.homeDirectory = user.home;
      home.stateVersion = "26.05";

      programs.home-manager.enable = true;
    };
  };
}
