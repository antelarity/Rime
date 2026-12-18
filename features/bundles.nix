{ den, ... }:
{
  den.aspects = with den.aspects; {
    base.includes = [
      autologin
      auth
      secrets
      graphics
      performance
      storage
      hardware
      xdg
      user-spec
    ];

    audio-stack.includes = [
      audio
      pamixer
      wireplumber
    ];

    net-stack.includes = [
      bore-cli
      network
      proxy-suite
      tg-ws-proxy
      zapret
    ];

    shell.includes = [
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
    ];

    dev.includes = [
      android-tools
      colmena
      git
      nix
      nixd
      nixfmt
      python3
      rtk
      ast-grep
      qwen
      free-search-mcp
      opencode
    ];

    desktop.includes = [
      nihil
      fonts
      icons
      kitty
      zed
      libreoffice
      jocalsend
      audio-stack
      net-stack
    ];

    gaming.includes = [
      bottles
      pineconemc
      cordial
    ];
  };
}
