{ ... }:
{
  den.hosts.x86_64-linux.rime = {
    gpu = "nvidia";
    bluetooth = false;

    # regenerate on the host with: sudo nixos-facter -o hosts/rime/facter.json
    facter = ./facter.json;

    keyboardLayout = "us,ru";
    xkbOptions = "grp:alt_shift_toggle";

    defaultLocale = "en_US.UTF-8";
    locale = "ru_RU.UTF-8";
    timeZone = "Europe/Moscow";
    polzaBaseUrl = "https://polza.ai/api/v1";

    # connector hdmi-a-1 drives the dell e190s at 1280x1024@60
    nihil = {
      user = "antelarity";

      outputs."HDMI-A-1" = {
        width = 1280;
        height = 1024;
      };
      primaryOutput = "HDMI-A-1";

      clipboard = 8;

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
      ];
      binds.screenshot = "SUPER + SHIFT + S";

      nilo.enable = true;
    };

    # facter cannot infer these at eval time; keep the generated values
    initrdAvailableKernelModules = [
      "xhci_pci"
      "ahci"
      "usbhid"
      "usb_storage"
      "sd_mod"
      "btrfs"
    ];
    kernelParams = [ "consoleblank=0" ];

    # nihil defaults only keep_alive, max_loaded_models and no_cloud
    # add these vars to fit the 32k context in 8 gb vram
    ollamaEnvironmentVariables = {
      OLLAMA_FLASH_ATTENTION = "1";
      OLLAMA_KV_CACHE_TYPE = "q8_0";
    };

    deployment.allowLocalDeployment = true;
    dataMount = "/mnt/HDD";

    secretsFile = ./secrets.yaml;
    secretsAgeKeyFile = "/home/antelarity/.config/sops/age/keys.txt";

    fileSystems = {
      "/" = {
        device = "none";
        fsType = "tmpfs";
        options = [
          "mode=755"
          "size=4G"
        ];
      };
      "/persist" = {
        device = "/dev/disk/by-partuuid/4a54e0fa-3512-4fee-a3b4-9c380225aeac";
        fsType = "btrfs";
        options = [
          "compress=zstd:3"
          "noatime"
          "ssd"
          "discard=async"
          "space_cache=v2"
        ];
        neededForBoot = true;
      };
      "/nix" = {
        device = "/persist/nix";
        fsType = "none";
        options = [ "bind" ];
        neededForBoot = true;
      };
      "/home" = {
        device = "/persist/home";
        fsType = "none";
        options = [ "bind" ];
        neededForBoot = true;
      };
      "/boot" = {
        device = "/dev/disk/by-uuid/4469-5942";
        fsType = "vfat";
        options = [
          "fmask=0077"
          "dmask=0077"
        ];
      };
      "/mnt/HDD" = {
        device = "/dev/disk/by-label/HDD";
        fsType = "ext4";
        options = [
          "nofail"
          "users"
        ];
      };
    };

    swapDevices = [
      { device = "/dev/disk/by-uuid/65fc8fb7-d8ea-4ad5-840e-e590a8f0a64f"; }
    ];
  };
}
