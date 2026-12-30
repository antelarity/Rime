{ ... }:
{
  den.aspects.apps.gaming.bottles.homeManager = { pkgs, ... }: {
    # use the native package so it follows the system gtk theme
    # silence the unsupported-environment popup; upstream supports only its sandboxed package
    home.packages = [
      (pkgs.bottles.override { removeWarningPopup = true; })
    ];

    dconf.settings."com/usebottles/bottles" = {
      show-funding = false;
    };
  };
}
