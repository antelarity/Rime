{
  description = "Rime — dendritic NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # flake-parts needs a nixpkgs-lib input. Follow nixpkgs to avoid a second pin.
    nixpkgs-lib.follows = "nixpkgs";

    import-tree.url = "github:denful/import-tree";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs-lib";
    };

    # Den has no inputs, so it needs no follows.
    den.url = "github:denful/den";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Import Nihil module files from the flake input. Follow our inputs to avoid duplicate pins.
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

    # This network cannot reach FlakeHub. Pin Determinate and its inputs to GitHub.
    git-hooks-nix = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    determinate = {
      url = "github:DeterminateSystems/determinate";
      # Determinate normally skips the nixpkgs follows to avoid cache misses.
      # Follow nixpkgs here to avoid FlakeHub.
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
      nixpkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;

      # Nihil hardcodes its fonts in read-only design tokens.
      # Patch the source so the shell, lock screen, and viewers use Nordwand Mono too.
      nihilPatched = nixpkgs.runCommand "nihil-patched" { } ''
        cp -r ${inputs.nihil} $out
        chmod -R u+w $out
        substituteInPlace $out/theme/nihil.nix \
          --replace-fail 'dot   = "Doto";' 'dot   = "Nordwand Mono";' \
          --replace-fail 'sans  = "Space Grotesk";' 'sans  = "Nordwand Mono";' \
          --replace-fail 'mono  = "Space Mono";' 'mono  = "Nordwand Mono";' \
          --replace-fail 'code  = "JetBrainsMono Nerd Font";' 'code  = "Nerdwand Mono";' \
          --replace-fail 'icons = "JetBrainsMono Nerd Font";' 'icons = "Nerdwand Mono";'
      '';

      patchedInputs = inputs // {
        nihil = inputs.nihil // {
          outPath = nihilPatched;
        };
      };

      # Treat only hosts/*/default.nix and users/*/default.nix as modules.
      hostModules = ((inputs.import-tree.addPath ./hosts).match ".*/default\\.nix").files;
      userModules = ((inputs.import-tree.addPath ./users).match ".*/default\\.nix").files;
    in
    inputs.flake-parts.lib.mkFlake { inputs = patchedInputs; } {
      # Wire the root modules explicitly. import-tree loads every feature, user, and host module.
      imports = [
        ./den.nix
        ./hive.nix
        (inputs.import-tree ./features)
      ]
      ++ hostModules
      ++ userModules;
    };
}
