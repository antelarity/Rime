{ ... }:
{
  den.aspects.graphics.nixos = { ... }: {
    hardware.graphics = {
      enable = true;
      # Wine and Proton runners in Bottles need 32-bit graphics.
      enable32Bit = true;
    };

    # Host-specific GPU driver and DRM selection live in hosts/rime/default.nix.
    environment.sessionVariables = {
      QT_QPA_PLATFORM = "wayland";
      NIXOS_OZONE_WL = "1";
    };
  };

  den.aspects.performance.nixos = { pkgs, ... }: {
    # The [gpu] section needs an overclocking-enabled build.
    # It takes effect only from /etc/gamemode.ini.
    programs.gamemode = {
      enable = true;
      enableRenice = true;
      settings = {
        general = {
          renice = 5;
          desiredgov = "performance";
          softrealtime = "auto";
          inhibit_screensaver = 1;
        };
      };
    };

    services.scx-loader = {
      enable = true;
      config = {
        default_sched = "scx_lavd";
        default_mode = "Auto";
      };
    };

    services.ananicy = {
      enable = true;
      package = pkgs.ananicy-cpp;
      rulesProvider = pkgs.ananicy-rules-cachyos;
    };
  };

  # Host-specific mounts live in hosts/.
  den.aspects.storage.nixos = { ... }: {
    # The file manager and GTK portals need removable-media backends.
    services.udisks2.enable = true;
    services.gvfs.enable = true;
  };
}
