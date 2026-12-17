{ inputs, den, lib, ... }:
{
  imports = [ inputs.den.flakeModule ];

  # Acknowledge Den's scoped user content. Hosts accept user nixos content through den.batteries.user-aspects.
  den.migrations.user-host-content.acknowledged = true;

  den.default = {
    includes = [ den.batteries.hostname ];
    nixos.system.stateVersion = "26.05";
  };

  # Default every user to Home Manager; a host can override it.
  den.schema.user.classes = lib.mkDefault [ "homeManager" ];
}
