{ ... }:
{
  den.aspects.tools.core-utils.homeManager = { pkgs, ... }: {
    home.packages = with pkgs; [
      ast-grep
      eza
      fd
      file
      jq
      moreutils
      ripgrep
      rtk
      unzip
      wget
      zip
    ];
  };
}
