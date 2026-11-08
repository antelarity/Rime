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
    python3
    nixd
  ];
}