{ den, ... }:
{
  den.aspects.core.home-manager = {
    nixos = {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "backup";
        overwriteBackup = true;
      };
    };

    homeManager = {
      home.stateVersion = "26.05";
      programs.home-manager.enable = true;
    };
  };
}
