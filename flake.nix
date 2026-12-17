{
  description = "Rime — dendritic NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # flake-parts wants a nixpkgs-lib flake; reuse our nixpkgs.
    nixpkgs-lib.follows = "nixpkgs";

    import-tree.url = "github:denful/import-tree";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs-lib";
    };

    # Den has no inputs of its own, so there is nothing for nixpkgs to follow.
    den.url = "github:denful/den";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Nihil is consumed as a flake input rather than vendored; only its module
    # files are imported, so its inputs follow ours to avoid duplicate pins.
    nihil = {
      url = "github:poligle/Nihil-Shell";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
      inputs.stylix.follows = "stylix";
      inputs.zen-browser.follows = "zen-browser";
    };

    stylix = {
      url = "github:nix-community/stylix/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    proxy-suite = {
      url = "github:FUFSoB/proxy-suite-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    cordial = {
      url = "git+https://github.com/luohoa97/cordial?submodules=1";
    };

    colmena = {
      url = "github:nix-community/colmena";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # FlakeHub archives are unreachable from this network, so Determinate and
    # every input it would otherwise pull from FlakeHub are pinned to GitHub.
    # Its README normally recommends not following nixpkgs (cache misses);
    # following it is required here to avoid FlakeHub.
    git-hooks-nix = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    determinate = {
      url = "github:DeterminateSystems/determinate";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nix.url = "github:DeterminateSystems/nix-src";
      inputs.nix.inputs.nixpkgs.follows = "nixpkgs";
      inputs.nix.inputs.flake-parts.follows = "flake-parts";
      inputs.nix.inputs.git-hooks-nix.follows = "git-hooks-nix";
    };
  };

  outputs =
    inputs:
    let
      # hosts/ is the join point: only */default.nix is a module.
      hostModules = ((inputs.import-tree.addPath ./hosts).match ".*/default\\.nix").files;
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      # Root wiring (den defaults, the Colmena hive, the user identity) is
      # explicit; features/ is the dendritic aspect tree, plus each host's
      # default.nix from hosts/.
      imports = [
        ./den.nix
        ./hive.nix
        ./users/antelarity.nix
        (inputs.import-tree ./features)
      ] ++ hostModules;
    };
}
