{ inputs, ... }:
{
  den.aspects.desktop.stylix = {
    nixos = {
      imports = [ inputs.stylix.nixosModules.stylix ];

      # Stylix 26.05 targets kmscon and wayprompt, whose options are gone from unstable nixpkgs.
      # Disable both targets to avoid evaluation failure.
      stylix.targets.kmscon.enable = false;
      # Unused targets use options renamed in unstable nixpkgs.
      stylix.targets.regreet.enable = false;
      # The Stylix 26.05 pin against unstable nixpkgs is intentional.
      stylix.enableReleaseChecks = false;

      # NIHIL's base16 scheme omits variant, which Stylix defaults to "unspecified".
      # Zed only accepts "dark" or "light" for theme appearance.
      stylix.override.variant = "dark";
    };

    homeManager = {
      stylix.targets.wayprompt.enable = false;
      stylix.targets.river.enable = false;
      stylix.targets.rofi.enable = false;
      stylix.enableReleaseChecks = false;

      # Stylix 26.05 sets cursor fields without enabling generation.
      home.pointerCursor.enable = true;
    };
  };
}
