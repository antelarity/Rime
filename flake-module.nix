{ inputs, ... }:
let
  # treat only hosts/*/default.nix and users/*/default.nix as modules
  hostModules = ((inputs.import-tree.addPath ./hosts).match ".*/default\\.nix").files;
  userModules = ((inputs.import-tree.addPath ./users).match ".*/default\\.nix").files;

  stripNix = name: builtins.substring 0 (builtins.stringLength name - 4) name;

  walk = dir: path:
    let
      entries = builtins.readDir dir;
      names = builtins.attrNames entries;
      ignored = name: builtins.substring 0 1 name == "_";
      isDir = name: entries.${name} == "directory" && !(ignored name);
      isFeature = name:
        entries.${name} == "regular"
        && builtins.match ".*\\.nix" name != null
        && name != "default.nix"
        && !(ignored name);
      dirs = builtins.filter isDir names;
      files = builtins.filter isFeature names;
      childNames = builtins.attrNames (builtins.listToAttrs (
        map (name: { inherit name; value = null; }) (
          dirs ++ map stripNix files
        )
      ));
      subdirs = map (name: walk (dir + "/${name}") (path ++ [ name ])) dirs;
    in
      [{
        inherit path;
        children = map (name: path ++ [ name ]) childNames;
      }] ++ builtins.concatLists subdirs;

  setAttrByPath = path: value:
    if builtins.length path == 1 then {
      ${builtins.head path} = value;
    } else {
      ${builtins.head path} = setAttrByPath (builtins.tail path) value;
    };

  getAttrByPath = path: set:
    if builtins.length path == 1 then
      builtins.getAttr (builtins.head path) set
    else
      getAttrByPath (builtins.tail path) (builtins.getAttr (builtins.head path) set);

  # generate one meta aspect per feature directory
  featureMetaModules = map (entry: { den, ... }: {
    den.aspects = setAttrByPath entry.path {
      includes = map (childPath: getAttrByPath childPath den.aspects) entry.children;
    };
  }) (builtins.filter (entry: entry.path != [ ]) (walk ./features [ ]));
in
{
  # wire the root modules explicitly; import-tree loads every feature, user, and host module
  imports = [
    inputs.flake-file.flakeModules.default
    ./den.nix
    ./hive.nix
    (inputs.import-tree ./features)
  ]
  ++ featureMetaModules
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
