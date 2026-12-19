{ inputs, ... }:
{
  den.aspects.core.home-manager.nixos = {
    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "backup";
      overwriteBackup = true;
      # Nihil's home modules read flake inputs.
      extraSpecialArgs = { inherit inputs; };
    };
  };
}
