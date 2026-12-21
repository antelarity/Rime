{ inputs, ... }:
{
  den.aspects.desktop.nihil = {
    nixos =
      { config, lib, ... }:
      let
        spec = config.hostSpec;
        userNames = builtins.attrNames config.userSpecs;
        userName = lib.head userNames;
        userSpec = config.userSpecs.${userName};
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
        # Unused targets use options renamed in unstable nixpkgs.
        stylix.targets.regreet.enable = false;
        # The Stylix 26.05 pin against unstable nixpkgs is intentional.
        stylix.enableReleaseChecks = false;

        # NIHIL's base16 scheme omits variant, which Stylix defaults to "unspecified".
        # Zed only accepts "dark" or "light" for theme appearance.
        stylix.override.variant = "dark";

        # Feature default. Host settings come from hostSpec and user settings from userSpecs.
        nihil.settings = lib.mkMerge [
          {
            version = 1;
            host.name = config.networking.hostName;
            keyboard.layout = spec.keyboardLayout;
            outputs = spec.outputs;
            wallpaper = spec.wallpaper;
            bootSound = spec.bootSound;
            user = {
              name = userName;
              fullName = userSpec.description;
            };
            language = userSpec.nihil.settings.language;
            locale = userSpec.nihil.settings.locale;
            timeZone = userSpec.timeZone;
            clipboard = userSpec.nihil.settings.clipboard;
            programs = userSpec.nihil.settings.programs;
            binds = userSpec.nihil.settings.binds;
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
            deck = spec.deck;
          }
          (lib.optionalAttrs (spec.primaryOutput != null) {
            primaryOutput = spec.primaryOutput;
          })
        ];

        nihil.nilo = {
          enable = userSpec.nihil.nilo.enable;
          contextLength = userSpec.nihil.nilo.contextLength;
        };
      };

    homeManager =
      {
        config,
        lib,
        osConfig,
        pkgs,
        ...
      }:
      let
        # Nihil hardcodes the Bluetooth icon in frame/Status.qml.
        # Hide it on hosts without Bluetooth by patching the generated shell.
        # The service trigger holds the unpatched shell path without recursing through the overridden source.
        shell = pkgs.runCommand "nihil-shell" { } ''
          cp -r ${lib.head config.systemd.user.services.nihil-shell.Unit.X-Restart-Triggers} $out
          chmod -R u+w $out
          substituteInPlace $out/frame/Status.qml \
            --replace-fail 'glyph: !Bt.enabled ? Icons.btOff : Bt.connected.length > 0 ? Icons.btConnected : Icons.btOn' \
              'visible: false'
        '';
      in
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
        stylix.targets.river.enable = false;
        stylix.targets.rofi.enable = false;
        stylix.enableReleaseChecks = false;

        # Stylix 26.05 sets cursor fields without enabling generation.
        home.pointerCursor.enable = true;

        # Stylix sets only x-western Zen font prefs. Use the custom font for Cyrillic pages too.
        programs.zen-browser.profiles.default.settings = {
          "font.name.monospace.x-cyrillic" = osConfig.stylix.fonts.monospace.name;
          "font.name.sans-serif.x-cyrillic" = osConfig.stylix.fonts.monospace.name;
          "font.name.serif.x-cyrillic" = osConfig.stylix.fonts.monospace.name;
        };

        xdg.configFile."quickshell/nihil".source = lib.mkIf (!osConfig.hostSpec.bluetooth) (
          lib.mkForce shell
        );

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
