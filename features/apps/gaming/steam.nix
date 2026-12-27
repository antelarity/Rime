{ ... }:
{
  den.aspects.apps.gaming.steam = {
    nixos =
      { pkgs, ... }:
      {
        programs.steam = {
          enable = true;
          remotePlay.openFirewall = true;
          localNetworkGameTransfers.openFirewall = true;
          dedicatedServer.openFirewall = false;

          extraCompatPackages = with pkgs; [
            proton-ge-bin
          ];

          extraPackages = with pkgs; [
            gamescope
            mangohud
          ];
        };

        hardware = {
          steam-hardware.enable = true;
          graphics = {
            enable = true;
            enable32Bit = true;
          };
        };
      };

    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          protontricks
          (writeShellScriptBin "game-run" ''
            exec gamemoderun mangohud "$@"
          '')
        ];
      };
  };
}
