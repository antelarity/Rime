{
  description = "Rime - dendritic NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # flake-parts needs a nixpkgs-lib input. follow nixpkgs to avoid a second pin.
    nixpkgs-lib.follows = "nixpkgs";

    import-tree.url = "github:denful/import-tree";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs-lib";
    };

    # den has no inputs, so it needs no follows.
    den.url = "github:denful/den";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # import nihil module files from the flake input. follow our inputs to avoid duplicate pins.
    nihil = {
      url = "github:antelarity/Nihil-Rime";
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

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    colmena = {
      url = "github:nix-community/colmena";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # this network cannot reach flakehub. pin determinate and its inputs to github.
    git-hooks-nix = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    determinate = {
      url = "github:DeterminateSystems/determinate";
      # determinate normally skips the nixpkgs follows to avoid cache misses.
      # follow nixpkgs here to avoid flakehub.
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nix.url = "github:DeterminateSystems/nix-src";
      # nix-src pins a nixpkgs that still provides boost 1.89. fetch that rev from github instead of flakehub.
      inputs.nix.inputs.nixpkgs.url = "github:NixOS/nixpkgs/f68407657ad294471eb4b2e65d193df26edf729f";
      inputs.nix.inputs.flake-parts.follows = "flake-parts";
      inputs.nix.inputs.git-hooks-nix.follows = "git-hooks-nix";
    };
  };

  outputs =
    inputs:
    let
      # treat only hosts/*/default.nix and users/*/default.nix as modules.
      hostModules = ((inputs.import-tree.addPath ./hosts).match ".*/default\\.nix").files;
      userModules = ((inputs.import-tree.addPath ./users).match ".*/default\\.nix").files;
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      # wire the root modules explicitly. import-tree loads every feature, user, and host module.
      imports = [
        ./den.nix
        ./hive.nix
        (inputs.import-tree ./features)
      ]
      ++ hostModules
      ++ userModules;
    };
}
