{ ... }:
{
  den.aspects.tools.shell.starship.homeManager = { ... }: {
    programs.starship = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        add_newline = false;
        scan_timeout = 10;
        command_timeout = 500;

        format = "$directory$git_branch$git_status$nix_shell$fill$cmd_duration$line_break$character";

        directory = {
          style = "bold blue";
          truncation_length = 5;
          truncation_symbol = ".../";
          truncate_to_repo = false;
          substitutions = {
            Documents = "Docs";
            Downloads = "Downloads";
            Pictures = "Pics";
          };
        };

        git_branch = {
          style = "bold purple";
          symbol = " ";  # nf-pl-branch
          format = "on [$symbol$branch]($style) ";
        };

        git_status = {
          style = "bold red";
          conflicted = "=";
          ahead = ">";
          behind = "<";
          diverged = "<>";
          untracked = "?";
          modified = "!";
          staged = "+";
          renamed = "r";
          deleted = "x";
          stashed = "$";
        };

        nix_shell = {
          style = "bold cyan";
          symbol = "nix ";
          format = "via [$symbol$state]($style) ";
        };

        cmd_duration = {
          min_time = 500;
          style = "bold yellow";
          format = "took [$duration]($style) ";
        };

        character = {
          success_symbol = "[>](bold green)";
          error_symbol = "[>](bold red)";
          vimcmd_symbol = "[<](bold green)";
        };
      };
    };
  };
}
