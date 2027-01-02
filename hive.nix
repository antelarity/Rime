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
  # host closure: membership, feature groups, and den glue
  den.hosts.x86_64-linux.desktop.users.antelarity = { };
  den.hosts.x86_64-linux.laptop.users.antelarity = { };

  den.aspects.desktop.includes = with den.aspects; [
    ai
    core
    tools
    desktop
    apps
    den.batteries.user-aspects
  ];

  den.aspects.laptop.includes = with den.aspects; [
    core
    tools
    desktop
    apps.ayugram
    apps.helium
    apps.kitty
    apps.krita
    apps.libreoffice
    apps.localsend-rs
    apps.superseedr
    apps.zed
    den.batteries.user-aspects
  ];

  # user closure: roles, account wiring, shell policy, and host aspect projection
  den.aspects.antelarity.includes = [
    den.batteries.define-user
    den.aspects.core.roles.admin
    den.aspects.core.roles.networkmanager
    (den.batteries.user-shell "zsh")
    den.batteries.host-aspects
  ];

  flake.colmenaHive = inputs.colmena.lib.makeHive (
    {
      # makehive requires an initialized package set, not the nixpkgs flake input
      meta.nixpkgs = import inputs.nixpkgs { system = "x86_64-linux"; };
      defaults.deployment.replaceUnknownProfiles = false;
    }
    // nodes
  );
}
