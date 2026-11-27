{ inputs, ... }:
{
  den.aspects.dms.homeManager = { pkgs, ... }: {
    imports = [
      inputs.dms.homeModules.dank-material-shell
      inputs.dms.homeModules.niri
    ];

    # settings is config: plain data declared here, rendered to JSON by the HM
    # module and linked read-only from the store, so the GUI can read it but
    # never persist an edit. session is runtime state (wallpaper folder,
    # lock-screen positions, launcher history) owned by DMS alone: nothing here
    # seeds it, pins keys in it, or rewrites files DMS generates, so the
    # config/state split stays clean.
    programs.dank-material-shell = {
      enable = true;
      systemd.enable = true;
      settings = import ./_settings.nix;
      niri.includes = {
        enable = true;
        override = true;
        originalFileName = "hm";
        # No "layout": gaps, border and focus-ring are owned by
        # programs.niri.settings.
        #
        # No "cursor" either: dms/cursor.kdl would pin the theme DMS resolved at
        # startup over the one Matugen matches to the wallpaper.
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

    # The core snapshots NetworkManager state once, then subscribes to D-Bus;
    # a connection that finishes in that gap leaves the wifi widget stuck on
    # "disconnected". Hold startup until NM has an activated connection.
    # The leading "-" makes a 30s timeout non-fatal (no network still starts DMS).
    systemd.user.services.dms.Service.ExecStartPre = [
      "-${pkgs.networkmanager}/bin/nm-online -q -t 30"
    ];
  };

  flake-file.inputs.dms = {
    url = "github:duxlabs-dev/dux-shell/stable";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
