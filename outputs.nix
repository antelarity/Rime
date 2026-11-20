inputs:
inputs.flake-parts.lib.mkFlake { inherit inputs; } ({ config, lib, ... }:
let
  nixosModules = config.flake.modules.nixos;
  homeModules = config.flake.modules.homeManager;

  # What one host builds: the aspects it names (every aspect when it names
  # none), minus its exclusions, plus any host-only modules. A name that matches
  # no aspect in any class is a typo, so it throws instead of vanishing.
  modulesFor = name: host:
    let
      named =
        if host.aspects != null then host.aspects
        else builtins.attrNames nixosModules;
      isAspect = n: builtins.hasAttr n nixosModules || builtins.hasAttr n homeModules;
      unknown = builtins.filter (n: !isAspect n) named;
      selected = builtins.filter
        (n: builtins.hasAttr n nixosModules && !builtins.elem n host.exclude)
        named;
    in
    if unknown != [ ] then
      throw "hosts.${name}: no aspect named ${builtins.concatStringsSep ", " (map (n: "'${n}'") unknown)}"
    else
      map (n: nixosModules.${n}) selected ++ host.modules;
in
{
  imports = [
    inputs.flake-file.flakeModules.default
    inputs.flake-aspects.flakeModule
    # Every .nix file under modules/ is an aspect, except modules/hosts/: those
    # are plain NixOS modules (hardware, disks) the `hosts` registry below
    # attaches per machine, so importing them here would misread them as aspects.
    (inputs.import-tree ./modules).filterNot (lib.hasInfix "/hosts/")
  ];

  # One entry per host, declared by that host's own file in modules/host/.
  # Adding a machine is dropping a file there, not editing this registry.
  options.hosts = lib.mkOption {
    description = "Hosts this flake builds, each selecting the aspects it runs.";
    default = { };
    type = lib.types.attrsOf (lib.types.submodule {
      options = {
        system = lib.mkOption {
          type = lib.types.str;
          default = "x86_64-linux";
        };

        # null: every aspect applies, so a new module file keeps working with no
        # edit anywhere. A list: only those aspects. `exclude` trims either.
        aspects = lib.mkOption {
          type = lib.types.nullOr (lib.types.listOf lib.types.str);
          default = null;
        };

        exclude = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
        };

        # Host-only data that is not a program concern (hardware, disks).
        modules = lib.mkOption {
          type = lib.types.listOf lib.types.unspecified;
          default = [ ];
        };
      };
    });
  };

  config = {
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

    # Aspect selection happens here and nowhere else; the host name is the key,
    # so `networking.hostName` is stated once and any host may still override it.
    flake.nixosConfigurations = lib.mapAttrs (name: host:
      inputs.nixpkgs.lib.nixosSystem {
        inherit (host) system;
        modules = modulesFor name host
          ++ [ { networking.hostName = lib.mkDefault name; } ];
      }) config.hosts;
  };
})
