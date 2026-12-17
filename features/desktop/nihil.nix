# Nihil: resolved from the `nihil` flake input (MIT) instead of a vendored tree.
#
# Nihil owns the Wayland session. This aspect imports the subset of its NixOS
# modules that the shell and Hyprland session need, and the Home Manager
# modules that build the Quickshell shell. Rime keeps boot (limine), login
# (autologin), sops, facter, audio, network and deployment.
#
# Nihil owns every themed surface and Stylix is now its real theming engine:
# upstream modules/stylix.nix sets stylix.enable and
# stylix.base16Scheme = config.nihil.tokens.base16 (theme/nihil.nix), plus
# Nihil's cursor, fonts, wallpaper and opacity. GTK and the cursor are no longer
# hand-rolled here.
{ config, inputs, ... }:
let
  identity = config.identity;
in
{
  den.aspects.nihil = {
    nixos =
      { lib, ... }:
      {
        imports = [
          inputs.stylix.nixosModules.stylix
          # Options and derived packages: tokens, outputs, wallpapers, fonts,
          # sounds. Imports ./nilo.nix and ./settings.nix.
          "${inputs.nihil}/modules/nihil.nix"
          "${inputs.nihil}/modules/binds.nix"
          "${inputs.nihil}/modules/deck.nix"
          "${inputs.nihil}/modules/boot-sound.nix"
          "${inputs.nihil}/modules/nix.nix"
          # User and session.
          "${inputs.nihil}/modules/users.nix"
          "${inputs.nihil}/modules/packages.nix"
          "${inputs.nihil}/modules/hyprland.nix"
          "${inputs.nihil}/modules/nihil-cli.nix"
          # Canonical Stylix wiring: enable, base16Scheme (theme/nihil.nix),
          # cursor, fonts, wallpaper and opacity.
          "${inputs.nihil}/modules/stylix.nix"
        ];

        # Stylix release-26.05 still targets kmscon and wayprompt, whose
        # options were removed from our unstable nixpkgs; leave those targets
        # off so their removed-option definitions don't fail evaluation.
        stylix.targets.kmscon.enable = false;

        # Feature defaults only. Host settings (host name, outputs, wallpaper,
        # boot sound, keyboard layout) live in hosts/rime/default.nix; user
        # settings (user, language, locale, time zone) live in
        # users/antelarity.nix. Nihil's modules/settings.nix merges the parts.
        nihil.settings = lib.mkMerge [
          {
            version = 1;


          nilo = {
            enable = true;
            acceleration = "cuda";
            integratedGpu = false;
          };
          clipboard = 8;

          # NIHIL's default Terminal program is bound "SUPER + Super_L": a
          # modifier as the key, so Hyprland fires it on SUPER-down and every
          # SUPER chord launches kitty. Program keys are not bind actions, so
          # override the program list itself with Lua-safe combos.
          programs = [
            {
              name = "Terminal";
              exec = "kitty";
              keys = "SUPER + T";
            }
            {
              name = "Files";
              exec = "thunar";
              keys = "SUPER + E";
            }
            {
              name = "Zen";
              exec = "zen-beta";
              keys = "SUPER + B";
            }
          ];
          binds.screenshot = "SUPER + SHIFT + S";
          }
        ];

        # Native Nihil option: context window Nilo asks Ollama for.
        # Default 16384 is what the Wordle run exceeded (16667).
        nihil.nilo.contextLength = 32768;

        # Nihil only mkDefaults KEEP_ALIVE / MAX_LOADED_MODELS / NO_CLOUD.
        # Add the two Ollama vars that make 32k fit in 8 GB VRAM.
        services.ollama.environmentVariables = {
          OLLAMA_FLASH_ATTENTION = "1";
          OLLAMA_KV_CACHE_TYPE = "q8_0";
        };

        # Den states the description through identity.name; keep one value.
        users.users.${identity.name}.description = lib.mkForce identity.name;
      };

    homeManager =
      { pkgs, lib, osConfig, ... }:
      {
        # Stylix's NixOS module auto-imports its Home Manager module for each
        # user (homeManagerIntegration.autoImport defaults to true) and copies
        # the system scheme, so importing inputs.stylix.homeModules.stylix here
        # too would define read-only options twice.
        imports = [
          "${inputs.nihil}/home/shell.nix"
          "${inputs.nihil}/home/wallpaper.nix"
          "${inputs.nihil}/home/scripts.nix"
          "${inputs.nihil}/home/hyprland.nix"
          "${inputs.nihil}/home/hyprlock.nix"
          "${inputs.nihil}/home/hypridle.nix"
          "${inputs.nihil}/home/clipboard.nix"
          # kitty and fastfetch read osConfig.nihil.tokens. Stylix owns the
          # palette and GTK/cursor theming. Zen uses Nihil's own beta module and
          # is themed by Stylix's zen-browser target.
          "${inputs.nihil}/home/kitty.nix"
          "${inputs.nihil}/home/fastfetch.nix"
          "${inputs.nihil}/home/zen.nix"
          # GTK theme, icon theme (shell.nix reads gtk.iconTheme.name) and CSS,
          # layered on Stylix's colours.
          "${inputs.nihil}/home/gtk.nix"
        ];

        stylix.targets.wayprompt.enable = false;

        # Rime's autologin starts Hyprland directly (no UWSM), so Home Manager
        # must start hyprland-session.target on hyprland.start; upstream turns
        # this off because its greetd session goes through uwsm.
        wayland.windowManager.hyprland.systemd.enable = lib.mkForce true;

        # The console side is set by features/core/base.nix.
        wayland.windowManager.hyprland.settings.config.input.kb_options =
          osConfig.services.xserver.xkb.options;

        # The shell's terminal command points at the Home Manager profile;
        # Rime installs kitty on the system path, so add it to the profile too.
        home.packages = [ pkgs.kitty ];
      };
  };
}
