{ ... }:
{
  den.aspects.core.performance.nixos = { pkgs, ... }: {
    # The [gpu] section needs an overclocking-enabled build.
    # It takes effect only from /etc/gamemode.ini.
    programs.gamemode = {
      enable = true;
      enableRenice = true;
      settings = {
        general = {
          renice = 5;
          desiredgov = "performance";
          softrealtime = "auto";
          inhibit_screensaver = 1;
        };
      };
    };

    services.scx-loader = {
      enable = true;
      config = {
        default_sched = "scx_lavd";
        default_mode = "Auto";
      };
    };

    services.ananicy = {
      enable = true;
      package = pkgs.ananicy-cpp;
      rulesProvider = pkgs.ananicy-rules-cachyos;
    };
  };
}
