{ ... }:
{
  den.aspects.core-utils.homeManager = { pkgs, ... }: {
    # Plain CLI utilities with nothing to configure: archives, file(1), and
    # downloads. ripgrep backs the `grep` alias in shell/zsh.nix.
    home.packages = with pkgs; [
      fd
      file
      moreutils
      ripgrep
      unzip
      wget
      zip
    ];
  };
}
