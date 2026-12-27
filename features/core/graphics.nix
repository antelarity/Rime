{ den, ... }:
{
  den.schema.host.imports = [
    ({ lib, ... }: {
      options.gpu = lib.mkOption {
        type = lib.types.enum [
          "nvidia"
          "amd"
          "none"
        ];
        default = "none";
        description = "Primary GPU vendor.";
      };
    })
  ];

  den.aspects.core.graphics.nixos =
    {
      config,
      host,
      lib,
      ...
    }:
    {
      hardware.graphics = {
        enable = true;
        # wine and proton runners in bottles need 32-bit graphics.
        enable32Bit = true;
      };

      services.xserver.videoDrivers =
        if host.gpu == "nvidia" then
          [ "nvidia" ]
        else if host.gpu == "amd" then
          [ "amdgpu" ]
        else
          [ ];

      hardware.nvidia = lib.mkIf (host.gpu == "nvidia") {
        modesetting.enable = true;
        open = true;
        nvidiaSettings = true;
        powerManagement.enable = true;
        nvidiaPersistenced = true;
        package = config.boot.kernelPackages.nvidiaPackages.stable;
      };

      # load nvidia modules in initrd so hyprland finds a modeset drm device at session start.
      # the modeset kernel parameter is set below.
      boot.initrd.kernelModules = lib.optionals (host.gpu == "nvidia") [
        "nvidia"
        "nvidia_modeset"
        "nvidia_uvm"
        "nvidia_drm"
      ];

      boot.kernelParams = lib.optionals (host.gpu == "nvidia") [ "nvidia_drm.modeset=1" ];

      # the login shell needs gpu and renderer selection too, so set them session-wide.
      environment.sessionVariables = {
        QT_QPA_PLATFORM = "wayland";
        NIXOS_OZONE_WL = "1";
      }
      // lib.optionalAttrs (host.gpu == "nvidia") {
        WLR_DRM_DEVICES = "/dev/dri/card1";
        WLR_RENDERER = "gles2";
        GBM_BACKEND = "nvidia-drm";
        LIBVA_DRIVER_NAME = "nvidia";
      };
    };
}
