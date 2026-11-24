# Colmena hive: meta + near-empty defaults + hosts discovered by import-tree.
#
# There is no host list here. Each hosts/<name>/default.nix declares its own
# Den host/user/aspects and is imported by default.nix into the Den module tree;
# the directory name is the node name. The node's NixOS module is that host's
# mainModule from the evaluated Den tree.
let
  sources = import ./npins;
  inputs = (import ./with-inputs.nix) (x: x);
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
