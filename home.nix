{ config, inputs, user, ... }:
{
  imports = [
    inputs.dms.homeModules.dank-material-shell
    inputs.dms.homeModules.niri
    inputs.dux-calendar.homeModules.dank-calendar
    inputs.dux-files.homeModules.dux-files
    inputs.dux-search.homeModules.dsearch
    inputs.niri.homeModules.niri
    inputs.zen-browser.homeModules.twilight
    inputs.sops-nix.homeManagerModules.sops

    # One file per concern; the DMS data itself stays in config/dms.
    ./modules/home/kitty.nix
    # One file per CLI tool, aggregated by its own default.nix.
    ./modules/home/cli
    ./modules/home/xdg.nix
    ./modules/home/theming.nix
    # Owns the Matugen template registry the theming modules register into.
    ./modules/home/matugen.nix
    ./modules/home/cursor.nix
    ./modules/home/shell.nix
    ./modules/home/niri.nix
    ./modules/home/dms.nix
    ./modules/home/dux-apps.nix
    ./modules/home/gaming.nix
    ./modules/home/sober.nix
    ./modules/home/zed.nix
    ./modules/home/zen.nix
  ];

  home.username = user.name;
  home.homeDirectory = user.home;
  home.stateVersion = "26.05";

  # secrets
  sops = {
    defaultSopsFile = ./secrets.yaml;
    age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
    secrets."polza_api_key" = { };
  };
}