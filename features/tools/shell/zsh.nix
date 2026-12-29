{ ... }:
{
  den.aspects.tools.shell.zsh = {
    nixos = { ... }: {
      programs.zsh.enable = true;
      programs.zsh.enableCompletion = false;
    };

    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
        programs.zsh = {
          enable = true;
          enableCompletion = true;
          completionInit = ''
            fpath+=${pkgs.zsh-completions}/share/zsh/site-functions
            autoload -U compinit && compinit
            zmodload -i zsh/complist
          '';

          autosuggestion = {
            enable = true;
            strategy = [
              "history"
              "completion"
              "match_prev_cmd"
            ];
            highlight = "fg=${config.lib.stylix.colors.withHashtag.base03}";
          };

          syntaxHighlighting.enable = true;
          historySubstringSearch.enable = true;

          history = {
            size = 100000;
            save = 100000;
            extended = true;
            ignoreDups = true;
            ignoreAllDups = true;
            ignoreSpace = true;
            share = true;
            expireDuplicatesFirst = true;
            findNoDups = true;
            saveNoDups = true;
          };

          setOptions = [
            "AUTO_CD"
            "INTERACTIVE_COMMENTS"
            "NO_BEEP"
            "EXTENDED_GLOB"
            "COMPLETE_IN_WORD"
            "ALWAYS_TO_END"
          ];

          plugins = [
            {
              name = "fzf-tab";
              src = "${pkgs.zsh-fzf-tab}/share/fzf-tab";
              file = "fzf-tab.zsh";
            }
          ];

          shellAliases = {
            ls = "eza --icons --group-directories-first";
            la = "eza -a --icons --group-directories-first";
            ll = "eza -lah --icons --group-directories-first";
            tree = "eza --tree --icons";
          };

          initContent = lib.mkMerge [
            (lib.mkOrder 540 ''
              zstyle ':completion:*' menu select
              zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
              zstyle ':completion:*' completer _expand _complete _correct _approximate
              zstyle ':completion:*' group-name ""
              zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
              zstyle ':completion:*' list-colors "''${(s.:.)LS_COLORS}"
              zstyle ':completion:*' special-dirs true
              zstyle ':completion:*' squeeze-slashes true
            '')

            (lib.mkOrder 920 ''
              zstyle ':fzf-tab:*' fzf-flags --height=60% --layout=reverse --border=rounded
              zstyle ':fzf-tab:*' use-fzf-default-opts yes
              zstyle ':fzf-tab:*' switch-group '<' '>'
              zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always --icons=always $realpath'
            '')

            (lib.mkOrder 950 ''
              bindkey '^ ' autosuggest-accept
            '')
          ];
        };
      };
  };
}
