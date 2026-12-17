{ inputs, ... }:
{
  den.aspects.nihil = {
    nixos =
      { ... }:
      {
        imports = [
          inputs.stylix.nixosModules.stylix
          "${inputs.nihil}/modules/nihil.nix"
          "${inputs.nihil}/modules/binds.nix"
          "${inputs.nihil}/modules/deck.nix"
          "${inputs.nihil}/modules/boot-sound.nix"
          "${inputs.nihil}/modules/nix.nix"
          "${inputs.nihil}/modules/users.nix"
          "${inputs.nihil}/modules/packages.nix"
          "${inputs.nihil}/modules/hyprland.nix"
          "${inputs.nihil}/modules/nihil-cli.nix"
          "${inputs.nihil}/modules/stylix.nix"
        ];

        # Stylix 26.05 targets kmscon and wayprompt, whose options are gone from unstable nixpkgs.
        # Disable both targets to avoid evaluation failure.
        stylix.targets.kmscon.enable = false;

        # Feature default. Host settings live in hosts/rime/default.nix and user settings in users/antelarity.nix.
        nihil.settings.version = 1;
      };

    homeManager =
      { lib, osConfig, ... }:
      {
        # Stylix auto-imports its Home Manager module for each user.
        # Importing inputs.stylix.homeModules.stylix here would define read-only options twice.
        imports = [
          "${inputs.nihil}/home/shell.nix"
          "${inputs.nihil}/home/wallpaper.nix"
          "${inputs.nihil}/home/scripts.nix"
          "${inputs.nihil}/home/hyprland.nix"
          "${inputs.nihil}/home/hyprlock.nix"
          "${inputs.nihil}/home/hypridle.nix"
          "${inputs.nihil}/home/clipboard.nix"
          "${inputs.nihil}/home/fastfetch.nix"
          "${inputs.nihil}/home/zen.nix"
          "${inputs.nihil}/home/gtk.nix"
        ];

        stylix.targets.wayprompt.enable = false;

        # Autologin starts Hyprland without UWSM. Force hyprland-session.target to start on hyprland.start.
        wayland.windowManager.hyprland.systemd.enable = lib.mkForce true;

        wayland.windowManager.hyprland.settings.config.input.kb_options =
          osConfig.services.xserver.xkb.options;

        # Nihil binds mouse drags with drag = true, which fires only on release.
        # Hyprland requires mouse = true for mouse binds.
        wayland.windowManager.hyprland.extraConfig = ''
          hl.unbind("SUPER + mouse:272")
          hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
          hl.unbind("mouse:274")
          hl.bind("mouse:274", hl.dsp.window.drag(), { mouse = true })
        '';
      };
  };
}
