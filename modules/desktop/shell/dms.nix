{ inputs, ... }:
{
  den.aspects.dms = {
    nixos = { ... }: {
      shell.ownsSession = true;
    };

    homeManager =
      { config, pkgs, ... }:
      let
        settings = import ./_settings.nix;
      in
      {
        imports = [
          inputs.dms.homeModules.dank-material-shell
          inputs.dms.homeModules.niri
        ];

        # Phone Connect: the kdeconnectd daemon plus the DankKDEConnect DMS
        # plugin (battery, find-my-phone, SMS, clipboard, notification
        # mirroring). sshfs backs the plugin's SFTP file browsing.
        services.kdeconnect.enable = true;
        home.packages = [ pkgs.sshfs ];

        # settings is config: plain data declared here, rendered to JSON by the
        # HM module and linked read-only from the store, so the GUI can read it
        # but never persist an edit. session is runtime state (wallpaper folder,
        # lock-screen positions, launcher history) owned by DMS alone: nothing
        # here seeds it, pins keys in it, or rewrites files DMS generates, so
        # the config/state split stays clean.
        programs.dank-material-shell = {
          enable = true;
          systemd.enable = true;

          # Plugin enablement lives in plugin_settings.json, and PluginService
          # defaults unknown plugins to disabled, so write the file explicitly
          # to turn the plugin on.
          managePluginSettings = true;
          plugins.DankKDEConnect.src = "${
            pkgs.fetchFromGitHub {
              owner = "duxlabs-dev";
              repo = "dux-plugins";
              rev = "a486ffcf15f81d578710fae31d6129b3a210d3f5";
              hash = "sha256-9JQCQBKdGr+t1lzYttda/NUXdyGA2oq7CSE/3nHkWdE=";
            }
          }/DankKDEConnect";

          # The icon name is owned by the icons aspect; only the explicit
          # per-mode flag stays in the shell settings so it never probes
          # settings.ini or GSettings.
          settings = settings // {
            iconThemeDark = config.theming.iconTheme.name;
            iconThemeLight = config.theming.iconTheme.name;
          };
          niri.includes = {
            enable = true;
            override = true;
            originalFileName = "hm";
            # No "layout": gaps, border and focus-ring are owned by
            # programs.niri.settings.
            #
            # No "cursor" either: dms/cursor.kdl would pin the theme DMS
            # resolved at startup over the one Matugen matches to the
            # wallpaper.
            filesToInclude = [
              "alttab"
              "binds-next"
              "binds"
              "colors"
              "outputs"
              "windowrules"
              "wpblur"
            ];
          };
        };

        # The core snapshots NetworkManager state once, then subscribes to
        # D-Bus; a connection that finishes in that gap leaves the wifi widget
        # stuck on "disconnected". Hold startup until NM has an activated
        # connection. The leading "-" makes a 30s timeout non-fatal (no
        # network still starts DMS).
        systemd.user.services.dms.Service.ExecStartPre = [
          "-${pkgs.networkmanager}/bin/nm-online -q -t 30"
        ];

        # What this shell provides to the rest of the desktop. Consumers read
        # shell.* (desktop/shell.nix) and never name DMS.
        shell = {
          restart = "systemctl --user restart dms.service";
          palette = {
            zen = "${config.xdg.configHome}/dms/zen.css";
            gtk = "dank-colors.css";
            qt = "${config.xdg.dataHome}/color-schemes/DankMatugen.colors";
          };
          cursorSize = settings.cursorSettings.size;
          zedTheme = {
            dark = "DankShell Dark";
            light = "DankShell Light";
          };
        };
      };
  };

  flake-file.inputs.dms = {
    url = "github:duxlabs-dev/dux-shell/stable";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
