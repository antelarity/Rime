{
  inputs,
  den,
  lib,
  ...
}:
let
  featuresDir = ./features;

  # every directory under features/ is an aspect. a directory aspect includes
  # its child files and subdirectory aspects, so including a group pulls its
  # whole subtree. features allow at most two directory levels (file depth 3).
  mkDirAspects =
    path: dir:
    let
      entries = builtins.readDir dir;
      names = builtins.attrNames entries;

      isDir = name: entries.${name} == "directory";
      isNix = name: entries.${name} == "regular" && lib.hasSuffix ".nix" name;

      childPath = name: path ++ [ (if isDir name then name else lib.removeSuffix ".nix" name) ];
      childAspect = name: lib.getAttrFromPath (childPath name) den.aspects;

      dirs = builtins.filter isDir names;
      files = builtins.filter isNix names;
    in
    if builtins.length path > 2 then
      throw "features/: directory depth exceeds 2 under ${toString dir}"
    else
      {
        includes = map childAspect (files ++ dirs);
      }
      // builtins.listToAttrs (
        map (name: {
          inherit name;
          value = mkDirAspects (path ++ [ name ]) (dir + "/${name}");
        }) dirs
      );

  featureAspects = builtins.removeAttrs (mkDirAspects [ ] featuresDir) [ "includes" ];
in
{
  flake-file.inputs = {
    den.url = "github:denful/den";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  imports = [ inputs.den.flakeModule ];

  den.aspects = featureAspects;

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
