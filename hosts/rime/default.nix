{ den, ... }:
{
  den.hosts.x86_64-linux.rime = {
    users.antelarity = { };

    gpu = "nvidia";
    bluetooth = false;

    # regenerate on the host with: sudo nixos-facter -o hosts/rime/facter.json.
    facter = ./facter.json;

    keyboardLayout = "us,ru";
    xkbOptions = "grp:alt_shift_toggle";

    # connector hdmi-a-1 drives the dell e190s at 1280x1024@60.
    nihil = {
      outputs."HDMI-A-1" = {
        width = 1280;
        height = 1024;
      };
      primaryOutput = "HDMI-A-1";
    };

    # facter cannot infer these at eval time. keep the generated values.
    initrdAvailableKernelModules = [
      "xhci_pci"
      "ahci"
      "usbhid"
      "usb_storage"
      "sd_mod"
    ];
    kernelParams = [ "consoleblank=0" ];

    # nihil defaults only keep_alive, max_loaded_models and no_cloud.
    # add these vars to fit the 32k context in 8 gb vram.
    ollamaEnvironmentVariables = {
      OLLAMA_FLASH_ATTENTION = "1";
      OLLAMA_KV_CACHE_TYPE = "q8_0";
    };

    deployment.allowLocalDeployment = true;

    primaryUser = "antelarity";
    secretsFile = ./secrets.yaml;
  };

  # the host aspect is the machine composition root: features + users.
  # the host and user aspects share the name. den.schema.user.classes defaults users to homemanager.
  den.aspects.rime = {
    includes = with den.aspects; [
      core
      tools
      desktop
      apps
      # host-side include fans out, so every host user gets an account.
      den.batteries.define-user
      den.batteries.user-aspects
    ];

    nixos = {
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
}
