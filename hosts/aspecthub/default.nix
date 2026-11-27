# Host opt-ins: user, aspects, hardware, boot, and deployment.
{ den, ... }:
let
  # Reusable aspects grouped by category; safe on both host and user.
  reuse = with den.aspects; [
    # apps
    zed
    zen

    # desktop
    cursor
    dms
    dux
    icons
    matugen
    niri
    theming

    # development
    android-tools
    colmena
    git
    nix-tools
    nixd
    nms
    python3

    # gaming
    bottles
    protonup-qt
    sober

    # host
    autologin
    flatpak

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
    bluetooth
    fonts
    graphics
    keyboard
    locale
    performance
    storage

    # system (services)
    llama-cpp

    # terminal
    fzf
    kitty
    micro
    starship
    zoxide
    zsh

    # tools
    bat
    btop
    cava
    cliphist
    core-utils
    eza
    fastfetch
    imagemagick
    jq
    pipes
    terminal-rain-lightning
    unimatrix
    wl-clipboard

    # user
    xdg
  ];
in
{
  # Host and user bind to aspects of the same name.
  den.hosts.x86_64-linux.aspecthub.users.nixidev.classes = [ "homeManager" ];

  # Boot, hardware, and transport.
  den.aspects.aspecthub = {
    includes = reuse ++ [
      den.aspects.home-manager
      den.aspects.rayfish
    ];

    nixos = {
      imports = [ ./hardware.nix ];

      boot.loader.limine.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;
      boot.kernelParams = [
        "nvidia_drm.modeset=1"
        "consoleblank=0"
      ];

      # Rayfish is not reachable yet; build/apply this node locally.
      deployment.targetHost = null;
      deployment.targetUser = "root";
      deployment.allowLocalDeployment = true;
    };
  };

  # User content (home-manager) comes from the same aspects.
  den.aspects.nixidev.includes = reuse;
}
