# Nihil: vendored upstream (modules/desktop/nihil/_upstream, MIT, upstream
# commit adcea0a7559f06ef1cb58ecf2654f19c170c2e96). The leading underscore
# keeps upstream's .nix files out of import-tree.
#
# Nihil owns the Wayland session. This aspect imports the subset of its NixOS
# modules that the shell and Hyprland session need, and the Home Manager
# modules that build the Quickshell shell. Rime keeps boot (limine), login
# (autologin), sops, facter, audio, network and theming.
#
# Nihil owns every themed surface: the shell and kitty/fastfetch/zen/
# hyprlock/wallpaper read nihil.tokens, and GTK, icons and the cursor are
# configured below. No stylix and no rime.theme.
{ ... }:
{
  den.aspects.nihil = {
    nixos =
      { lib, ... }:
      {
        imports = [
          # Options and derived packages: tokens, outputs, wallpapers, fonts,
          # sounds. Imports ./nilo.nix and ./settings.nix.
          ./_upstream/modules/nihil.nix
          ./_upstream/modules/binds.nix
          ./_upstream/modules/deck.nix
          ./_upstream/modules/boot-sound.nix
          ./_upstream/modules/nix.nix
          # User and session.
          ./_upstream/modules/users.nix
          ./_upstream/modules/packages.nix
          ./_upstream/modules/hyprland.nix
          ./_upstream/modules/nihil-cli.nix
        ];

        # The machine's settings.json, read by modules/settings.nix. Kept here
        # rather than in upstream's flake so it stays in Rime's host tree.
        nihil.settings = {
          version = 1;

          user = {
            name = "antelarity";
            fullName = "antelarity";
          };
          host.name = "rime";
          language = "en";
          locale = "en_US.UTF-8";
          timeZone = "Europe/Moscow";
          keyboard = {
            layout = "us,ru";
            variant = "";
            model = "";
          };

          # Real connector from /sys/class/drm and `hyprctl monitors`:
          # HDMI-A-1, Dell E190S, 1280x1024@60.
          outputs."HDMI-A-1" = {
            width = 1280;
            height = 1024;
            bar = true;
            pitch = 9;
            mode = "preferred";
            position = "auto";
            scale = 1;
            transform = 0;
          };
          primaryOutput = "HDMI-A-1";
          wallpaper = "night";

          nilo = {
            enable = false;
            acceleration = "cpu";
            integratedGpu = false;
          };
          deck = {
            enable = false;
            interfaces = [ ];
            bluetooth = true;
          };
          bootSound = false;
          clipboard = 8;

          # NIHIL's default Terminal program is bound "SUPER + Super_L": a
          # modifier as the key, so Hyprland fires it on SUPER-down and every
          # SUPER chord launches kitty. Program keys are not bind actions, so
          # override the program list itself with Lua-safe combos.
          programs = [
            {
              name = "Terminal";
              exec = "kitty";
              keys = "SUPER + Return";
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
        };

        # Den states the description through identity.name; keep one value.
        users.users.antelarity.description = lib.mkForce "antelarity";
      };

    homeManager =
      { pkgs, lib, ... }:
      {
        imports = [
          ./_upstream/home/shell.nix
          ./_upstream/home/wallpaper.nix
          ./_upstream/home/scripts.nix
          ./_upstream/home/hyprland.nix
          ./_upstream/home/hyprlock.nix
          ./_upstream/home/hypridle.nix
          ./_upstream/home/clipboard.nix
          # Nihil's own theming, no stylix: kitty and fastfetch already read
          # osConfig.nihil.tokens; zen.nix is patched to do the same.
          ./_upstream/home/kitty.nix
          ./_upstream/home/fastfetch.nix
          ./_upstream/home/zen.nix
        ];

        # GTK, icon and cursor theming now live here instead of rime-theme.
        gtk = {
          enable = true;
          theme = {
            name = "adw-gtk3-dark";
            package = pkgs.adw-gtk3;
          };
          iconTheme = {
            name = "Papirus-Dark";
            package = pkgs.papirus-icon-theme;
          };
        };
        home.pointerCursor = {
          name = "Bibata-Material-Noir";
          size = 24;
          package = import ./_cursor-package.nix { inherit pkgs lib; };
          gtk.enable = true;
          x11.enable = true;
        };
        home.sessionVariables.XCURSOR_SIZE = "24";

        # Rime's autologin starts Hyprland directly (no UWSM), so Home Manager
        # must start hyprland-session.target on hyprland.start; upstream turns
        # this off because its greetd session goes through uwsm.
        wayland.windowManager.hyprland.systemd.enable = lib.mkForce true;

        # The shell's terminal command points at the Home Manager profile;
        # Rime installs kitty on the system path, so add it to the profile too.
        home.packages = [ pkgs.kitty ];
      };
  };
}
