{ ... }:
{
  den.aspects.fonts.nixos = { pkgs, ... }: {
    fonts.packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      nerd-fonts.symbols-only
      material-symbols
      inter
      (pkgs.google-fonts.override {
        fonts = [
          "Doto"
          "Space Grotesk"
          "Space Mono"
        ];
      })
    ];
    fonts.fontconfig.defaultFonts = {
      sansSerif = [ "Inter" ];
      monospace = [ "JetBrainsMono Nerd Font" ];
    };
  };
}
