{
  inputs,
  den,
  lib,
  ...
}:
{
  imports = [ inputs.den.flakeModule ];

  # acknowledge scoped user content in den; hosts accept user nixos content through den.batteries.user-aspects
  den.migrations.user-host-content.acknowledged = true;

  den.default = {
    includes = [ den.batteries.hostname ];

    nixos = {
      system.stateVersion = "26.05";
    };
  };

  # default every user to home manager; a host can override it
  den.schema.user.classes = lib.mkDefault [ "homeManager" ];
}
