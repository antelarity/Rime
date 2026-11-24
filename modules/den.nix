# Global Den configuration: framework wiring and defaults shared by every entity.
#
# Host- and user-specific declarations live with the host under hosts/, not
# here. This file stays machine-agnostic: it only declares the framework inputs
# and the defaults every entity inherits.
{ inputs, den, ... }:
{
  # Den itself, plus flake-file's npins writer (declares and writes the pins).
  imports = [
    inputs.den.flakeModule
    inputs.flake-file.flakeModules.npins
  ];

  # The machinery this file consumes. write-npins prunes any pin not declared
  # somewhere in the tree, so the framework inputs are declared here.
  flake-file.inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    den.url = "github:denful/den";
    import-tree.url = "github:denful/import-tree";
    flake-file.url = "github:denful/flake-file";
    with-inputs.url = "github:denful/with-inputs";
  };

  # Adopt Den's end state: user-placed aspects no longer leak into the host.
  # This is one global switch, not per-machine, so it stays here.
  den.migrations.user-host-content.acknowledged = true;

  # Truly universal only: OS identity and the hostname from the host entry.
  den.default = {
    includes = [ den.batteries.hostname ];
    nixos.system.stateVersion = "26.05";
  };
}
