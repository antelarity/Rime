{ config, pkgs, lib, user, ... }:

let
  autologin_on_7 = pkgs.autologin.overrideAttrs (_: {
    postPatch = ''
      substituteInPlace "main.c" \
        --replace-fail "setup_vt(1);" "setup_vt(7);" \
        --replace-fail "XDG_VTNR=1" "XDG_VTNR=7"
    '';
  });
in
{
  imports = [
    ./hardware-configuration.nix
  ];

  # boot
  boot.loader.limine.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelParams = [ "nvidia_drm.modeset=1" "consoleblank=0" ];

  # secondary drive (never format)
  fileSystems."/mnt/data" = {
    device = "/dev/disk/by-uuid/066b2e5b-dc66-40a1-b45f-c319335b7d87";
    fsType = "ext4";
    options = [ "nofail" "users" ];
  };
  systemd.tmpfiles.rules = [
    "d /mnt/data 0755 root root -"
  ];

  # nix
  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.settings.auto-optimise-store = true;
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 10d";
  };

  # secrets
  sops = {
    defaultSopsFile = ./secrets.yaml;
    age.keyFile = "${user.home}/.config/sops/age/keys.txt";
    secrets."polza_api_key" = { };
  };

  # locale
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
  services.xserver.xkb = {
    layout = "us,ru";
    variant = "";
    options = "grp:alt_shift_toggle";
  };

  # network
  networking.hostName = "nix";
  networking.networkmanager.enable = true;
  # Quad9 primary/secondary with Cloudflare reserve; NM must not rewrite
  # resolvconf or it drops these to the DHCP-provided servers.
  networking.nameservers = [ "9.9.9.9" "149.112.112.112" "1.1.1.1" "1.0.0.1" ];
  networking.networkmanager.dns = "none";

  # users
  users.users.${user.name} = {
    isNormalUser = true;
    description = user.name;
    extraGroups = [ "networkmanager" "wheel" "seat" ];
    shell = pkgs.zsh;
  };
  programs.zsh.enable = true;
  services.seatd.enable = true;

  # flatpak: Sober (Roblox) ships only as a Flatpak. This nixpkgs pin's
  # module has no `packages` option, so install from the flatpakref in a
  # oneshot — idempotent (flatpak exits 0 when already installed) and it
  # pulls the runtimes. Sober keeps its own writable state in ~/.var/app.
  services.flatpak.enable = true;
  xdg.portal.enable = true;
  systemd.services.flatpak-sober = {
    description = "Install Sober (Roblox) via Flatpak";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" "flatpak-system-helper.service" ];
    unitConfig.ConditionPathExists = "!/var/lib/flatpak/app/org.vinegarhq.Sober";
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      ${pkgs.flatpak}/bin/flatpak install --system --noninteractive --assumeyes \
        https://dl.flathub.org/repo/appstream/org.vinegarhq.Sober.flatpakref
    '';
  };

  # packages
  environment.systemPackages = with pkgs; [
    kitty
    micro
    autologin_on_7
    bore-cli
    # niri 26.04 has no built-in Xwayland; it spawns this on demand for any
    # X11 client (and for Sober if it is switched back to its X11 backend).
    xwayland-satellite
  ];
  programs.nix-ld.enable = true;

  # autologin
  systemd.services.autologin = {
    enable = true;
    restartIfChanged = lib.mkForce false;
    description = "Autologin";
    after = [ "systemd-user-sessions.service" "plymouth-quit-wait.service" ];
    serviceConfig = {
      ExecStart = "${autologin_on_7}/bin/autologin ${user.name} ${config.programs.niri.package}/bin/niri-session";
      Type = "simple";
      IgnoreSIGPIPE = "no";
      SendSIGHUP = "yes";
      TimeoutStopSec = "30s";
      KeyringMode = "shared";
      Restart = "always";
      RestartSec = "10";
    };
    startLimitBurst = 5;
    startLimitIntervalSec = 30;
    aliases = [ "display-manager.service" ];
    wantedBy = [ "multi-user.target" ];
  };
  security.pam.services.autologin = {
    enable = true;
    name = "autologin";
    startSession = true;
    setLoginUid = true;
    updateWtmp = true;
  };

  # niri
  programs.niri.enable = true;
  systemd.user.services.niri.enableDefaultPath = false;
  xdg.portal.config.niri = {
    "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
  };

  # audio
  services.pipewire.enable = true;
  services.pipewire.pulse.enable = true;

  # storage / file manager backends (dux-files)
  services.udisks2.enable = true;
  services.gvfs.enable = true;

  # performance
  security.polkit.enable = true;
  hardware.bluetooth.enable = false;
  # Sober is launched via gamemoderun (desktop entry in home.nix). The [gpu]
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
  services.scx = {
    enable = true;
    scheduler = "scx_lavd";
  };
  services.ananicy = {
    enable = true;
    package = pkgs.ananicy-cpp;
    rulesProvider = pkgs.ananicy-rules-cachyos;
  };

  # fonts
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.symbols-only
    material-symbols
    inter
  ];
  fonts.fontconfig.defaultFonts = {
    sansSerif = [ "Inter" ];
    monospace = [ "JetBrainsMono Nerd Font" ];
  };

  # graphics
  hardware.graphics = {
    enable = true;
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
  environment.sessionVariables = {
    QT_QPA_PLATFORM = "wayland";
    NIXOS_OZONE_WL = "1";
    WLR_DRM_DEVICES = "/dev/dri/card1";
    WLR_RENDERER = "gles2";
    GBM_BACKEND = "nvidia_drm";
    LIBVA_DRIVER_NAME = "nvidia";
    POLZA_BASE_URL = "https://polza.ai/api/v1";
  };

  programs.throne = {
    enable = true;
    tunMode.enable = true;
  };

  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 4d --keep 3";
    flake = "${user.home}/nix-config";
  };

  system.stateVersion = "26.05";
}
