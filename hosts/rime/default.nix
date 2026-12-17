{ den, ... }:
let
  reuse = with den.aspects; [
    libreoffice
    zed
    kitty
    localsend

    nihil

    android-tools
    colmena
    git
    nix
    nixd
    nixfmt
    python3

    bottles
    pineconemc
    cordial

    autologin

    bore-cli
    network
    proxy-suite
    tg-ws-proxy
    zapret

    auth
    secrets

    audio
    pamixer
    wireplumber

    graphics
    performance
    storage

    fzf
    micro
    starship
    zoxide
    zsh

    bat
    btop
    cliphist
    core-utils
    eza
    jq
    libnotify
    wl-clipboard
    rtk
    ast-grep
    qwen

    xdg
  ];
in
{
  # The host and user aspects share the name. den.schema.user.classes defaults users to homeManager.
  den.hosts.x86_64-linux.rime.users.antelarity = { };

  den.aspects.rime = {
    includes = reuse ++ [
      den.aspects.home-manager
      den.aspects.rayfish
      den.batteries.user-aspects
    ];

    nixos =
      { config, lib, ... }:
      {
        # Host-specific Nihil settings. Feature defaults live in features/desktop/nihil.nix and user settings in users/antelarity.nix.
        nihil.settings = lib.mkMerge [
          {
            host.name = "rime";
            keyboard.layout = "us,ru";

            # Connector HDMI-A-1 drives the Dell E190S at 1280x1024@60.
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
            bootSound = false;

            # This host has an NVIDIA GPU and no integrated GPU.
            nilo = {
              acceleration = "cuda";
              integratedGpu = false;
            };

            deck = {
              enable = false;
              interfaces = [ ];
              bluetooth = false;
            };
          }
        ];

        # Switch key for the host's us,ru layout.
        services.xserver.xkb.options = "grp:alt_shift_toggle";

        services.xserver.videoDrivers = [ "nvidia" ];
        hardware.nvidia = {
          modesetting.enable = true;
          open = true;
          nvidiaSettings = true;
          powerManagement.enable = true;
          nvidiaPersistenced = true;
          package = config.boot.kernelPackages.nvidiaPackages.stable;
        };

        # Load NVIDIA modules in initrd so Hyprland finds a modeset DRM device at session start.
        # nvidia_drm.modeset=1 is set in kernelParams.
        boot.initrd.kernelModules = [
          "nvidia"
          "nvidia_modeset"
          "nvidia_uvm"
          "nvidia_drm"
        ];

        # The login shell needs GPU and renderer selection too, so set them session-wide.
        environment.sessionVariables = {
          WLR_DRM_DEVICES = "/dev/dri/card1";
          WLR_RENDERER = "gles2";
          GBM_BACKEND = "nvidia_drm";
          LIBVA_DRIVER_NAME = "nvidia";
        };

        # Nihil defaults only KEEP_ALIVE, MAX_LOADED_MODELS and NO_CLOUD.
        # Add these vars to fit the 32k context in 8 GB VRAM.
        services.ollama.environmentVariables = {
          OLLAMA_FLASH_ATTENTION = "1";
          OLLAMA_KV_CACHE_TYPE = "q8_0";
        };

        # This host has no Bluetooth hardware.
        hardware.bluetooth.enable = false;

        # Regenerate on the host with: sudo nixos-facter -o hosts/rime/facter.json.
        hardware.facter.reportPath = ./facter.json;

        # The container-generated facter.json records virtualisation "container_other", which NixOS does not know.
        # NixOS enables enableRedistributableFirmware and Intel microcode only for bare metal.
        # Without linux-firmware the RTL8192EE card cannot load its firmware and NetworkManager finds no wifi.
        # Set both explicitly until you regenerate the report on the host.
        hardware.enableRedistributableFirmware = true;
        hardware.cpu.intel.updateMicrocode = true;

        boot.loader.limine.enable = true;
        boot.loader.efi.canTouchEfiVariables = true;
        boot.kernelParams = [
          "nvidia_drm.modeset=1"
          "consoleblank=0"
        ];

        # Facter cannot infer these at eval time. Keep the generated values.
        boot.initrd.availableKernelModules = [
          "xhci_pci"
          "ahci"
          "usbhid"
          "usb_storage"
          "sd_mod"
        ];
        boot.kernelModules = [ "kvm-intel" ];

        fileSystems."/" = {
          device = "/dev/disk/by-uuid/f1dd9d1d-2fba-49b8-a91a-4aa68bee6a64";
          fsType = "ext4";
        };
        fileSystems."/boot" = {
          device = "/dev/disk/by-uuid/4469-5942";
          fsType = "vfat";
          options = [
            "fmask=0077"
            "dmask=0077"
          ];
        };
        swapDevices = [
          { device = "/dev/disk/by-uuid/65fc8fb7-d8ea-4ad5-840e-e590a8f0a64f"; }
        ];

        # Never format this secondary drive.
        fileSystems."/mnt/data" = {
          device = "/dev/disk/by-uuid/066b2e5b-dc66-40a1-b45f-c319335b7d87";
          fsType = "ext4";
          options = [
            "nofail"
            "users"
          ];
        };
        # No Flatpak on this host; remove leftover stores on activation.
        services.flatpak.enable = false;
        systemd.tmpfiles.rules = [
          "d /mnt/data 0755 root root -"
          "R /var/lib/flatpak"
          "R /var/cache/flatpak"
        ];

        # Rayfish is not reachable yet. Build and apply this node locally.
        deployment.targetHost = null;
        deployment.targetUser = "root";
        deployment.allowLocalDeployment = true;
      };
  };

  secretsFile = ./secrets.yaml;
}
