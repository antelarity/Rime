{ ... }:
{
  den.hosts.x86_64-linux.laptop = {
    cpu = "amd";
    gpu = "amd";
    bluetooth = true;

    # regenerate on the host with: sudo nixos-facter -o hosts/laptop/facter.json
    facter = ./facter.json;

    keyboardLayout = "us,ru";
    xkbOptions = "grp:alt_shift_toggle";

    defaultLocale = "en_US.UTF-8";
    locale = "ru_RU.UTF-8";
    timeZone = "Europe/Moscow";
    polzaBaseUrl = "https://polza.ai/api/v1";

    # the internal eDP-1 panel is 1920x1080
    nihil = {
      user = "antelarity";

      outputs."eDP-1" = {
        width = 1920;
        height = 1080;
        scale = 1.25;
      };
      primaryOutput = "eDP-1";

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
    };

    # facter cannot infer these at eval time; keep the generated values
    initrdAvailableKernelModules = [
      "xhci_pci"
      "nvme"
      "usbhid"
      "usb_storage"
      "sd_mod"
    ];
    kernelParams = [ "consoleblank=0" ];

    deployment.allowLocalDeployment = true;

    secretsAgeKeyFile = "/persist/var/lib/sops-nix/key.txt";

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
        device = "/dev/disk/by-uuid/5053cd63-626f-4e57-b7a7-5dfd672b02f6";
        fsType = "ext4";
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
        device = "/dev/disk/by-uuid/1D8B-98C3";
        fsType = "vfat";
        options = [
          "fmask=0077"
          "dmask=0077"
        ];
      };
    };

    swapDevices = [
      { device = "/dev/disk/by-uuid/004b3d21-f144-41bb-87ab-c4d0c3180209"; }
    ];
  };
}
