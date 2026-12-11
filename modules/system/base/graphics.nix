{ ... }:
{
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
}
