{ ... }:
{
  flake.aspects.micro = {
    nixos = { pkgs, ... }: {
      environment.systemPackages = [ pkgs.micro ];
    };

    homeManager = { ... }: {
      # micro comes from the system package list, so this only generates config
      # and installs no second copy.
      programs.micro = {
        enable = true;
        package = null;
        settings = {
          colorscheme = "simple";
          savecursor = true;
          syntax = true;
          clipboard = "external";
        };
      };
    };
  };
}
