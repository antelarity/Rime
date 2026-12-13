{ ... }:
{
  den.aspects.bluetooth.nixos = { ... }: {
    # No Bluetooth hardware here; the stack would only add a dead service.
    hardware.bluetooth.enable = false;
  };

  den.aspects.fonts.nixos = { pkgs, ... }: {
    fonts.packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      nerd-fonts.symbols-only
      material-symbols
      inter
      (pkgs.google-fonts.override {
        fonts = [
          "Doto"
          "Space Grotesk"
          "Space Mono"
        ];
      })
    ];
    fonts.fontconfig.defaultFonts = {
      sansSerif = [ "Inter" ];
      monospace = [ "JetBrainsMono Nerd Font" ];
    };
  };

  den.aspects.graphics.nixos = { config, ... }: {
    hardware.graphics = {
      enable = true;
      # Bottles' Wine/Proton runners are 32-bit.
      enable32Bit = true;
    };

    services.xserver.videoDrivers = [ "nvidia" ];
    hardware.nvidia = {
      modesetting.enable = true;
      open = true;
      nvidiaSettings = true;
      powerManagement.enable = true;
      nvidiaPersistenced = true;
      package = config.boot.kernelPackages.nvidiaPackages.stable;
    };

    # Load the NVIDIA modules in initrd so Hyprland has a modeset DRM device
    # before the session starts; nvidia_drm.modeset=1 is set in kernelParams.
    boot.initrd.kernelModules = [
      "nvidia"
      "nvidia_modeset"
      "nvidia_uvm"
      "nvidia_drm"
    ];

    # Driver/renderer selection for the compositor and its clients. The login
    # shell needs these too, so they are session-wide rather than niri-local.
    environment.sessionVariables = {
      QT_QPA_PLATFORM = "wayland";
      NIXOS_OZONE_WL = "1";
      WLR_DRM_DEVICES = "/dev/dri/card1";
      WLR_RENDERER = "gles2";
      GBM_BACKEND = "nvidia_drm";
      LIBVA_DRIVER_NAME = "nvidia";
    };
  };

  # The compositor keeps its own copy in desktop/nihil (nihil.settings.keyboard);
  # both have to agree or the console and the session disagree on the toggle.
  den.aspects.keyboard.nixos = { ... }: {
    services.xserver.xkb = {
      layout = "us,ru";
      variant = "";
      options = "grp:alt_shift_toggle";
    };
  };

  den.aspects.locale.nixos = { ... }: {
    time.timeZone = "Europe/Moscow";
    i18n.defaultLocale = "en_US.UTF-8";
    i18n.extraLocaleSettings = {
      LC_ADDRESS = "ru_RU.UTF-8";
      LC_IDENTIFICATION = "ru_RU.UTF-8";
      LC_MEASUREMENT = "ru_RU.UTF-8";
      LC_MONETARY = "ru_RU.UTF-8";
      LC_NAME = "ru_RU.UTF-8";
      LC_NUMERIC = "ru_RU.UTF-8";
      LC_PAPER = "ru_RU.UTF-8";
      LC_TELEPHONE = "ru_RU.UTF-8";
      LC_TIME = "ru_RU.UTF-8";
    };
  };

  den.aspects.performance.nixos = { pkgs, ... }: {
    # Sober is launched through gamemoderun (gaming/sober.nix). The [gpu]
    # section is deliberately unset: it needs an overclocking-enabled build and
    # only ever takes effect from /etc/gamemode.ini, which NixOS writes.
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

  # Reusable storage services only. Machine-specific mounts (the /mnt/data
  # by-uuid entry, its tmpfiles rule) live with their host under hosts/.
  den.aspects.storage.nixos = { ... }: {
    # Removable-media backends for the file manager and GTK portals.
    services.udisks2.enable = true;
    services.gvfs.enable = true;
  };
}
