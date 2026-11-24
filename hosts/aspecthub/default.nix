# This machine: its user, and every aspect the machine opts into.
#
# default.nix imports this file into the Den module tree (hosts/*/default.nix),
# so the declarations below are ordinary Den options. Colmena consumes the
# resulting host mainModule; the hardware import and transport settings travel
# with it through the host aspect's `nixos` class.
{ den, ... }:
let
  # Every reusable aspect this machine opts into, grouped by the tree category
  # that owns it. Den routes only the content matching each entity's class, so
  # the same set is safe on host and user.
  reuse = with den.aspects; [
    # apps
    zed
    zen

    # desktop
    cursor
    dms
    dux
    matugen
    niri
    theming

    # development
    android-tools
    colmena
    git
    nix-output-monitor
    nix-tools
    nixd
    nms
    nvd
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
  # Host and user are discovered from their names: the host aspect is
  # den.aspects.aspecthub, and users.<user> binds den.aspects.<user>.
  den.hosts.x86_64-linux.aspecthub.users.nixidev.classes = [ "homeManager" ];

  # This machine: boot, hardware, and opt-in transport.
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

      # BOOTSTRAP CONCESSION (temporary, not permanent): the Rayfish SSH
      # transport is not reachable yet, so Colmena builds/applies this node
      # locally. Restore the Rayfish address once the mesh is up.
      deployment.targetHost = null;
      deployment.targetUser = "root";
      deployment.allowLocalDeployment = true;
    };
  };

  # The user's own content (home-manager) comes from these same aspects.
  den.aspects.nixidev.includes = reuse;
}
