# Global Den wiring and defaults. Host/user-specific declarations live in hosts/.
{ inputs, den, ... }:
{
  # Den itself, plus flake-file's npins writer (declares and writes the pins).
  imports = [
    inputs.den.flakeModule
    inputs.flake-file.flakeModules.npins
  ];

  # Framework inputs; write-npins prunes undeclared pins.
  flake-file.inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    den.url = "github:denful/den";
    import-tree.url = "github:denful/import-tree";
    flake-file.url = "github:denful/flake-file";
    with-inputs.url = "github:denful/with-inputs";
  };

  # Den migration switch: user aspects no longer leak into the host.
  den.migrations.user-host-content.acknowledged = true;

  # Universal defaults only.
  den.default = {
    includes = [ den.batteries.hostname ];
    nixos.system.stateVersion = "26.05";
  };
}
