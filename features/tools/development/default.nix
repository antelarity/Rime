{ den, ... }:
{
  den.aspects.tools.development.includes = with den.aspects.tools.development; [
    android-tools
    colmena
    git
    nix
    nixd
    nixfmt
    python3
  ];
}
