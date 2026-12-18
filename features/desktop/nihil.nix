{ inputs, ... }:
{
  den.aspects.nihil = {
    nixos =
      { config, lib, ... }:
      let
        spec = config.hostSpec;
      in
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

        # Feature default. Host settings come from hostSpec and user settings live in users/antelarity.nix.
        nihil.settings = lib.mkMerge [
          {
            version = 1;
            host.name = config.networking.hostName;
            keyboard.layout = spec.keyboardLayout;
            outputs = lib.mapAttrs (_: output: {
              inherit (output)
                width
                height
                bar
                pitch
                mode
                position
                scale
                transform
                ;
            }) spec.outputs;
            wallpaper = spec.wallpaper;
            bootSound = spec.bootSound;
            nilo = {
              acceleration =
                {
                  nvidia = "cuda";
                  amd = "rocm";
                  none = "cpu";
                }
                .${spec.gpu};
              integratedGpu = spec.integratedGpu;
            };
            deck = {
              inherit (spec.deck) enable interfaces bluetooth;
            };
          }
          (lib.optionalAttrs (spec.primaryOutput != null) {
            primaryOutput = spec.primaryOutput;
          })
        ];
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
