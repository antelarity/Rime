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

    proxy-suite = {
      url = "github:FUFSoB/proxy-suite-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } ({ config, ... }: {
      systems = [ "x86_64-linux" ];

      # Every module under modules/ is one aspect; the tree needs no manifest.
      imports = [
        inputs.flake-aspects.flakeModule
        (inputs.import-tree ./modules)
      ];

      flake = let
        # Single source of truth for the user identity. Everything else derives
        # from this (nixos modules via specialArgs, home modules via
        # home.username/homeDirectory), so changing user or home path is a
        # one-line edit here.
        user = {
          name = "nixidev";
          home = "/home/nixidev";
        };

        # Every aspect that declares a class joins that class. New file = new
        # aspect = live config, with no include list to remember.
        nixosModules = builtins.attrValues config.flake.modules.nixos;
        homeModules = builtins.attrValues config.flake.modules.homeManager;
      in {
        nixosConfigurations.nix = inputs.nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs user; };
          modules = nixosModules ++ [
            inputs.home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.users.${user.name} = { imports = homeModules; };
              home-manager.extraSpecialArgs = { inherit inputs user; };
              home-manager.backupFileExtension = "backup";
              home-manager.overwriteBackup = true;
            }
          ];
        };
      };
    });
}
