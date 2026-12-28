{ inputs, ... }:
let
  # treat only hosts/*/default.nix and users/*/default.nix as modules
  hostModules = ((inputs.import-tree.addPath ./hosts).match ".*/default\\.nix").files;
  userModules = ((inputs.import-tree.addPath ./users).match ".*/default\\.nix").files;
in
{
  # wire the root modules explicitly; import-tree loads every feature, user, and host module
  imports = [
    inputs.flake-file.flakeModules.default
    ./den.nix
    ./hive.nix
    (inputs.import-tree ./features)
  ]
  ++ hostModules
  ++ userModules;

  flake-file = {
    description = "Rime - dendritic NixOS configuration";
    outputs = "inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } ./flake-module.nix";

    inputs = {
      flake-file.url = "github:denful/flake-file";

      den.url = "github:denful/den";

      home-manager = {
        url = "github:nix-community/home-manager/master";
        inputs.nixpkgs.follows = "nixpkgs";
      };

      colmena = {
        url = "github:nix-community/colmena";
        inputs.nixpkgs.follows = "nixpkgs";
      };

      flake-parts = {
        url = "github:hercules-ci/flake-parts";
        inputs.nixpkgs-lib.follows = "nixpkgs-lib";
      };

      nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
      nixpkgs-lib.follows = "nixpkgs";
      import-tree.url = "github:denful/import-tree";
    };
  };
}
