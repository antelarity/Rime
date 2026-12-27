{
  config,
  den,
  inputs,
  ...
}:
let
  hosts = config.den.hosts.x86_64-linux or { };
  nodes = builtins.mapAttrs (_: host: { imports = [ host.mainModule ]; }) hosts;
in
{
  flake-file.inputs.colmena = {
    url = "github:nix-community/colmena";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # host closure: membership, feature groups, and den glue.
  den.hosts.x86_64-linux.rime.users.antelarity = { };

  den.aspects.rime.includes = with den.aspects; [
    core
    tools
    desktop
    apps
    den.batteries.define-user
    den.batteries.user-aspects
  ];

  # user closure: account wiring, shell policy, and host aspect projection.
  den.aspects.antelarity.includes = [
    den.batteries.primary-user
    (den.batteries.user-shell "zsh")
    den.batteries.host-aspects
  ];

  flake.colmenaHive = inputs.colmena.lib.makeHive (
    {
      # makehive requires an initialized package set, not the nixpkgs flake input.
      meta.nixpkgs = import inputs.nixpkgs { system = "x86_64-linux"; };
      defaults.deployment.replaceUnknownProfiles = false;
    }
    // nodes
  );
}
