# Entry point: evaluate the aspect tree with Den under `lib.evalModules`.
#
# `with-inputs.nix` supplies a flake-compatible `inputs` attrset (npins pins
# resolved through with-inputs, including `inputs.self`). The modules under
# modules/ populate the evaluated config: modules/den.nix declares the framework
# wiring and global defaults, every other file is one reusable aspect. Each
# hosts/<name>/default.nix joins the same tree so a host declares its own
# host/user entries and aspects next to its hardware.
#
# There is no flake and no flake-parts here: the result is a plain evaluated
# module set. `import ./default.nix` returns that config; `hive.nix` consumes
# it for Colmena.
let
  with-inputs = import ./with-inputs.nix;

  outputs =
    inputs:
    (inputs.nixpkgs.lib.evalModules {
      # import-tree applied to a directory is a module that imports every
      # .nix file beneath it (excluding paths containing "/_"). Host files
      # join the same tree, but only */default.nix is a module there; a host's
      # hardware file is imported by that host's `nixos` aspect instead.
      modules =
        [ (inputs.import-tree ./modules) ]
        ++ ((inputs.import-tree.addPath ./hosts).match ".*/default\\.nix").files;
      specialArgs = {
        inherit inputs;
        inherit (inputs) self;
      };
    }).config;

in
with-inputs outputs
