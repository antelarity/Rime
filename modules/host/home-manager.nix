{ config, inputs, ... }:
let
  identity = config.identity;
  homeModules = builtins.attrValues config.flake.modules.homeManager;
in
{
  # Home Manager is wired here instead of in flake.nix, so the identity and the
  # module set are read from the tree rather than passed in as special args.
  flake.aspects.home-manager.nixos = {
    imports = [ inputs.home-manager.nixosModules.home-manager ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      users.${identity.name} = { imports = homeModules; };
      backupFileExtension = "backup";
      overwriteBackup = true;
    };
  };

  flake-file.inputs.home-manager = {
    url = "github:nix-community/home-manager/master";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
