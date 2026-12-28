{
  inputs,
  den,
  lib,
  ...
}:
{
  flake-file.inputs = {
    den.url = "github:denful/den";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  imports = [ inputs.den.flakeModule ];

  # acknowledge den's scoped user content. hosts accept user nixos content through den.batteries.user-aspects.
  den.migrations.user-host-content.acknowledged = true;

  den.default = {
    includes = [ den.batteries.hostname ];

    nixos = {
      system.stateVersion = "26.05";
    };
  };

  # default every user to home manager; a host can override it.
  den.schema.user.classes = lib.mkDefault [ "homeManager" ];
}
