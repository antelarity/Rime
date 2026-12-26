{ den, inputs, ... }:
{
  den.aspects.core.home-manager = {
    nixos = {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "backup";
        overwriteBackup = true;
        extraSpecialArgs = { inherit inputs; };
      };
    };

    homeManager = {
      home.stateVersion = "26.05";
      programs.home-manager.enable = true;
    };
  };
}
