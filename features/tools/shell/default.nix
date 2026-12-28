{ den, ... }:
{
  den.aspects.tools.shell.includes = with den.aspects.tools.shell; [
    carapace
    fzf
    starship
    zoxide
    zsh
  ];
}
