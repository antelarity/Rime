{ inputs, ... }:
{
  flake-file.inputs.stylix = {
    url = "github:nix-community/stylix/release-26.05";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.desktop.stylix = {
    nixos = {
      imports = [ inputs.stylix.nixosModules.stylix ];

      # the stylix chromium policy locks out the helium custom theme
      stylix.targets.chromium.enable = false;
      # stylix 26.05 targets kmscon and wayprompt, whose options are gone from unstable nixpkgs
      # disable both targets to avoid evaluation failure
      stylix.targets.kmscon.enable = false;
      # the stylix 26.05 regreet target sets the old programs.regreet option renamed in unstable nixpkgs
      stylix.targets.regreet.enable = false;
      # the stylix 26.05 pin against unstable nixpkgs is intentional
      stylix.enableReleaseChecks = false;
    };

    homeManager = {
      stylix.targets.wayprompt.enable = false;
      stylix.targets.river.enable = false;
      stylix.targets.rofi.enable = false;
      stylix.enableReleaseChecks = false;

      # stylix 26.05 sets cursor fields without enabling generation
      home.pointerCursor.enable = true;
    };
  };
}
