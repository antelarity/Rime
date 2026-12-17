# Host opt-ins: user, aspects, hardware, boot, and deployment.
{ den, lib, ... }:
let
  # Reusable aspects grouped by category; safe on both host and user.
  reuse = with den.aspects; [
    # apps
    libreoffice
    zed

    # desktop
    nihil

    # development
    android-tools
    colmena
    git
    nix
    nixd
    nixfmt
    python3

    # gaming
    bottles
    pineconemc
    cordial

    # host
    autologin

    # network
    bore-cli
    network
    proxy-suite
    tg-ws-proxy
    zapret

    # security
    auth
    secrets

    # system (audio)
    audio
    pamixer
    wireplumber

    # system (base)
    graphics
    keyboard
    locale
    performance
    storage

    # terminal
    fzf
    micro
    starship
    zoxide
    zsh

    # tools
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

    # core
    xdg
  ];
in
{
  # Host and user bind to aspects of the same name. The user aspect supplies
  # define-user / primary-user / user-shell; den.schema.user.classes defaults
  # the user to the homeManager class.
  den.hosts.x86_64-linux.rime.users.antelarity = { };

  # Boot, hardware, and transport.
  den.aspects.rime = {
    includes = reuse ++ [
      den.aspects.home-manager
      den.aspects.rayfish
    ];

    nixos = {
      # Host-specific Nihil settings; feature defaults live in
      # features/desktop/nihil.nix and user settings in users/antelarity.nix.
      nihil.settings = lib.mkMerge [
        {
          host.name = "rime";
          keyboard.layout = "us,ru";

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
          bootSound = false;

          # No Bluetooth hardware on this host; keep the deck BLE path off.
          deck = {
            enable = false;
            interfaces = [ ];
            bluetooth = false;
          };
        }
      ];

      # No Bluetooth hardware on this host; keep the stack off.
      hardware.bluetooth.enable = false;

      # nixos-facter (upstreamed into nixpkgs) replaces a hand-maintained
      # hardware.nix; regenerate on this machine with
      # `sudo nixos-facter -o hosts/rime/facter.json`.
      hardware.facter.reportPath = ./facter.json;

      # facter.json was generated inside a container, so it records
      # `"virtualisation": "container_other"` — a value NixOS does not know.
      # NixOS enables `enableRedistributableFirmware` and CPU microcode only
      # when facter reports bare metal (`virtualisation.none`), so this report
      # silently skips both. Without linux-firmware the RTL8192EE card cannot
      # load rtlwifi/rtl8192eefw.bin, no wlan0 appears, and NetworkManager
      # finds no wifi networks at boot. Set both explicitly here; regenerate
      # facter.json on the machine itself to correct the report.
      hardware.enableRedistributableFirmware = true;
      hardware.cpu.intel.updateMicrocode = true;

      boot.loader.limine.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;
      boot.kernelParams = [
        "nvidia_drm.modeset=1"
        "consoleblank=0"
      ];

      # Facter cannot infer these at eval time; keep the generated values.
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

      # Secondary drive; never format it.
      fileSystems."/mnt/data" = {
        device = "/dev/disk/by-uuid/066b2e5b-dc66-40a1-b45f-c319335b7d87";
        fsType = "ext4";
        options = [
          "nofail"
          "users"
        ];
      };
      systemd.tmpfiles.rules = [
        "d /mnt/data 0755 root root -"
      ];

      # Rayfish is not reachable yet; build/apply this node locally.
      deployment.targetHost = null;
      deployment.targetUser = "root";
      deployment.allowLocalDeployment = true;
    };
  };

  # User content (home-manager) comes from the same aspects.
  den.aspects.antelarity.includes = reuse;

  # This host's encrypted secrets (features/core/security/secrets.nix).
  secretsFile = ./secrets.yaml;
}
