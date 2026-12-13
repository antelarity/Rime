# Den's home-manager battery imports inputs.home-manager's NixOS module and
# forwards each user aspect's `homeManager` content to
# home-manager.users.<user>; only the shared options are set here.
{ ... }:
{
  den.aspects.home-manager.nixos = {
    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "backup";
      overwriteBackup = true;
    };
  };
}
