{ ... }:
{
  flake.aspects.core-utils.homeManager = { pkgs, ... }: {
    # Plain CLI utilities with nothing to configure: archives, file(1), and
    # downloads. ripgrep backs the `grep` alias in terminal/zsh.nix.
    home.packages = [
      pkgs.fd
      pkgs.file
      pkgs.ripgrep
      pkgs.unzip
      pkgs.wget
      pkgs.zip
    ];
  };
}
