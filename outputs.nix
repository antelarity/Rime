inputs:
inputs.flake-parts.lib.mkFlake { inherit inputs; } ({ config, ... }: {
  systems = [ "x86_64-linux" ];

  # The machinery this file itself consumes. flake-file writes these into
  # flake.nix, so no input is stated in two places.
  flake-file.inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    import-tree.url = "github:denful/import-tree";
    flake-aspects.url = "github:denful/flake-aspects";
    flake-file.url = "github:denful/flake-file";
  };

  imports = [
    inputs.flake-file.flakeModules.default
    inputs.flake-aspects.flakeModule
    (inputs.import-tree ./modules)
  ];

  # Every aspect that declares a class joins that class. New file = new aspect =
  # live config, with no include list to remember. No specialArgs: a module that
  # needs an input takes it as a module argument.
  flake.nixosConfigurations.nix = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = builtins.attrValues config.flake.modules.nixos;
  };
})
