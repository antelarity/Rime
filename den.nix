{
  inputs,
  den,
  lib,
  ...
}:
let
  featuresDir = ./features;

  # Every directory under features/ is an aspect. A directory aspect includes
  # its child files and subdirectory aspects, so including a group pulls its
  # whole subtree. Features allow at most two directory levels (file depth 3).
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
  imports = [ inputs.den.flakeModule ];

  den.aspects = featureAspects;

  # Acknowledge Den's scoped user content. Hosts accept user nixos content through den.batteries.user-aspects.
  den.migrations.user-host-content.acknowledged = true;

  den.default = {
    includes = [ den.batteries.hostname ];

    nixos = {
      system.stateVersion = "26.05";
    };
  };

  # Default every user to Home Manager; a host can override it.
  den.schema.user.classes = lib.mkDefault [ "homeManager" ];
}
