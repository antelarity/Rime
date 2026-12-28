{ den, ... }:
{
  den.aspects.desktop.includes = with den.aspects.desktop; [
    entries
    fonts
    icons
    nihil
    stylix
  ];
}
