{ ... }:
{
  den.aspects.tools.micro = {
    nixos = { pkgs, ... }: {
      environment.systemPackages = [ pkgs.micro ];
    };

    homeManager = { ... }: {
      # micro comes from the system package list. Set package = null to avoid a second copy.
      programs.micro = {
        enable = true;
        package = null;
        settings = {
          savecursor = true;
          syntax = true;
          clipboard = "external";
        };
      };
    };
  };
}
