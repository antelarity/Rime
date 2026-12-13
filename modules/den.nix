# Global Den wiring and defaults. Host/user declarations live in hosts/.
{
  inputs,
  den,
  lib,
  ...
}:
{
  # Plain flake-parts integration (no flake-file / npins layer).
  imports = [ inputs.den.flakeModule ];

  # Den migration switch: user aspects no longer leak into the host.
  den.migrations.user-host-content.acknowledged = true;

  # Universal defaults only.
  den.default = {
    includes = [ den.batteries.hostname ];
    nixos.system.stateVersion = "26.05";
  };

  # Every user gets Home Manager unless a host opts out.
  den.schema.user.classes = lib.mkDefault [ "homeManager" ];
}
