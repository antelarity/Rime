# Colmena hive as a flake output: `colmena build --on rime`.
# One node per Den host, named after the host.
{ config, inputs, ... }:
let
  hosts = config.den.hosts.x86_64-linux or { };
  nodes = builtins.mapAttrs (_: host: { imports = [ host.mainModule ]; }) hosts;
in
{
  flake.colmenaHive = inputs.colmena.lib.makeHive (
    {
      # makeHive is hermetic: this must be an initialized package set,
      # not the raw nixpkgs flake input.
      meta.nixpkgs = import inputs.nixpkgs { system = "x86_64-linux"; };
      defaults.deployment.replaceUnknownProfiles = false;
    }
    // nodes
  );
}
