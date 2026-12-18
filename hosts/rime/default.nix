{ den, ... }:
let
  reuse = with den.aspects; [
    libreoffice
    zed
    kitty
    jocalsend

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
    hardware

    fzf
    micro
    starship
    zoxide
    zsh
    opencode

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
    free-search-mcp
    opencode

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

    nixos = {
      hostSpec = {
        # This host has an NVIDIA GPU and no integrated GPU.
        gpu = "nvidia";
        integratedGpu = false;
        cpu = "intel";
        bluetooth = false;
        firmware = true;

        # Regenerate on the host with: sudo nixos-facter -o hosts/rime/facter.json.
        facter = ./facter.json;

        bootLoader = "limine";
        efiCanTouchVariables = true;

        keyboardLayout = "us,ru";
        # Switch key for the host's us,ru layout.
        xkbOptions = "grp:alt_shift_toggle";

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

        deck = {
          enable = false;
          interfaces = [ ];
          bluetooth = false;
        };

        # Facter cannot infer these at eval time. Keep the generated values.
        initrdAvailableKernelModules = [
          "xhci_pci"
          "ahci"
          "usbhid"
          "usb_storage"
          "sd_mod"
        ];
        kernelParams = [ "consoleblank=0" ];

        # Nihil defaults only KEEP_ALIVE, MAX_LOADED_MODELS and NO_CLOUD.
        # Add these vars to fit the 32k context in 8 GB VRAM.
        ollamaEnvironmentVariables = {
          OLLAMA_FLASH_ATTENTION = "1";
          OLLAMA_KV_CACHE_TYPE = "q8_0";
        };

        # No Flatpak on this host; remove leftover stores on activation.
        flatpak = false;
        dataMount = "/mnt/data";

        # Rayfish is not reachable yet. Build and apply this node locally.
        deployment = {
          targetHost = null;
          targetUser = "root";
          allowLocalDeployment = true;
        };
      };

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

      fileSystems."/mnt/data" = {
        device = "/dev/disk/by-uuid/066b2e5b-dc66-40a1-b45f-c319335b7d87";
        fsType = "ext4";
        options = [
          "nofail"
          "users"
        ];
      };
    };
  };

  secretsFile = ./secrets.yaml;
}
