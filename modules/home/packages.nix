{ pkgs, ... }:
{
  home.packages = with pkgs; [
    git
    nix-output-monitor
    nvd
    wl-clipboard
    cliphist
    pamixer
    wireplumber
    eza
    ripgrep
    fastfetch
    bat
    btop
    nixos-icons
    # the Matugen cursor hook reads the color template with jq
    jq
    python3
    nixd
  ];
}