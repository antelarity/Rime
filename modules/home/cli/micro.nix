{ ... }:
{
  # micro is in configuration.nix's systemPackages, so this only generates
  # config and installs no second copy.
  programs.micro = {
    enable = true;
    package = null;
    settings = {
      colorscheme = "simple";
      savecursor = true;
      syntax = true;
      clipboard = "external";
    };
  };
}