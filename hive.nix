# Colmena hive: meta, defaults, and hosts discovered from hosts/*/default.nix.
# The directory name is the node name; no host list lives here.
let
  sources = import ./npins;
  inputs = (import ./npins/inputs.nix) (x: x);
  cfg = import ./default.nix;

  # Discover hosts/*/default.nix; the directory name is the node name.
  hostFiles = ((inputs.import-tree.addPath ./hosts).match ".*/default\\.nix").files;
  nameOf = p: builtins.baseNameOf (builtins.dirOf p);

  nodes = builtins.listToAttrs (
    map (
      p:
      let
        name = nameOf p;
      in
      {
        inherit name;
        value = [ cfg.den.hosts.x86_64-linux.${name}.mainModule ];
      }
    ) hostFiles
  );
in
{
  meta.nixpkgs = sources.nixpkgs;
  defaults = {
    deployment.replaceUnknownProfiles = false;
  };
}
// nodes
