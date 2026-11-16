{ ... }:
{
  flake.aspects.zsh = {
    nixos = { ... }: {
      programs.zsh.enable = true;
    };

    homeManager = { ... }: {
      programs.zsh = {
        enable = true;
        enableCompletion = true;
        autosuggestion.enable = true;
        syntaxHighlighting.enable = true;
        shellAliases = {
          ls = "eza --icons --git --group-directories-first";
          ll = "eza -l --icons --git --group-directories-first";
          tree = "eza --tree --icons";
          cat = "bat --style=plain";
          grep = "rg";
          cd = "z";
          code = "zeditor";
        };
      };
    };
  };
}
