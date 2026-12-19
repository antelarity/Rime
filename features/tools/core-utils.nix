{ ... }:
{
  den.aspects.tools.core-utils.homeManager = { pkgs, ... }: {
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
