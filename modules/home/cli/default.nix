{ ... }:
{
  # One file per CLI tool, so each tool's reason for being installed lives next
  # to it. Adding a utility is a new file plus one line here.
  imports = [
    ./android-tools.nix
    ./bat.nix
    ./btop.nix
    ./cava.nix
    ./cliphist.nix
    ./eza.nix
    ./fastfetch.nix
    ./fd.nix
    ./file.nix
    ./git.nix
    ./globe-cli.nix
    ./imagemagick.nix
    ./jq.nix
    ./micro.nix
    ./nix-output-monitor.nix
    ./nixd.nix
    ./nms.nix
    ./nvd.nix
    ./pamixer.nix
    ./pipes.nix
    ./python3.nix
    ./ripgrep.nix
    ./terminal-rain-lightning.nix
    ./unimatrix.nix
    ./unzip.nix
    ./wget.nix
    ./wireplumber.nix
    ./wl-clipboard.nix
    ./zip.nix
  ];
}