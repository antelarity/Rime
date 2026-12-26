{ config, inputs, ... }:
let
  hosts = config.den.hosts.x86_64-linux or { };
  nodes = builtins.mapAttrs (_: host: { imports = [ host.mainModule ]; }) hosts;
in
{
  flake.colmenaHive = inputs.colmena.lib.makeHive (
    {
      # makehive requires an initialized package set, not the nixpkgs flake input.
      meta.nixpkgs = import inputs.nixpkgs { system = "x86_64-linux"; };
      defaults.deployment.replaceUnknownProfiles = false;
    }
    // nodes
  );
}
