{ ... }:
{
  flake.aspects.performance.nixos = { pkgs, ... }: {
    # Sober is launched through gamemoderun (games/sober.nix). The [gpu]
    # section is deliberately unset: it needs an overclocking-enabled build and
    # only ever takes effect from /etc/gamemode.ini, which NixOS writes.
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
