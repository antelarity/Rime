{ ... }:
{
  den.aspects.ai.writing.writing-utils.homeManager =
    { pkgs, ... }:
    {
      home.packages = [
        pkgs.dejavu_fonts
        pkgs.imagemagick
        pkgs.liberation_ttf
        pkgs.poppler-utils
        pkgs.python3Packages.weasyprint
      ];

      xdg.configFile."opencode/skills/writing-utils/SKILL.md".source = ./SKILL.md;
    };
}
