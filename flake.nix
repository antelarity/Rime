{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    flake-parts.url = "github:hercules-ci/flake-parts";
    # Walks a directory and imports every .nix file as a flake-parts module,
    # so no file ever needs an `imports = [ ./thing.nix ]` line.
    import-tree.url = "github:denful/import-tree";
    # Transposes flake.aspects.<name>.<class> into flake.modules.<class>.<name>,
    # so one file can describe a program's NixOS and Home Manager halves.
    flake-aspects.url = "github:denful/flake-aspects";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dms = {
      url = "github:duxlabs-dev/dux-shell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    niri = {
      url = "github:epireyn/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dux-files = {
      url = "github:duxlabs-dev/dux-files";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dux-calendar = {
      url = "github:duxlabs-dev/dux-calendar";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dux-search = {
      url = "github:duxlabs-dev/dux-search";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];

      imports = [ inputs.flake-aspects.flakeModule ];

      flake = let
        # Single source of truth for the user identity. Everything else derives
        # from this (configuration.nix via specialArgs, home.nix via
        # config.home.*), so changing user or home path is a one-line edit here.
        user = {
          name = "nixidev";
          home = "/home/nixidev";
        };
      in {
        nixosConfigurations.nix = inputs.nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs user; };
          modules = [
            ./configuration.nix
            inputs.sops-nix.nixosModules.sops
            inputs.home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.users.${user.name} = import ./home.nix;
              home-manager.extraSpecialArgs = { inherit inputs user; };
              home-manager.backupFileExtension = "backup";
              home-manager.overwriteBackup = true;
            }
          ];
        };
      };
    };
}
