{ ... }:
{
  den.aspects.sober = {
    nixos = { pkgs, ... }: {
      # Sober (Roblox) ships only as a Flatpak. This nixpkgs pin's module has no
      # `packages` option, so install from the flatpakref in a oneshot —
      # idempotent (flatpak exits 0 when already installed) and it pulls the
      # runtimes. Sober keeps its own writable state in ~/.var/app.
      systemd.services.flatpak-sober = {
        description = "Install Sober (Roblox) via Flatpak";
        wantedBy = [ "multi-user.target" ];
        wants = [ "network-online.target" ];
        after = [
          "network-online.target"
          "flatpak-system-helper.service"
        ];
        unitConfig.ConditionPathExists = "!/var/lib/flatpak/app/org.vinegarhq.Sober";
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        script = ''
          ${pkgs.flatpak}/bin/flatpak install --system --noninteractive --assumeyes \
            https://dl.flathub.org/repo/appstream/org.vinegarhq.Sober.flatpakref
        '';
      };
    };

    homeManager = { pkgs, ... }: {
      # Sober's Wayland client is unusable here (niri#2682, sober#1671): text
      # boxes take no input. Force its X11 backend, which works.
      xdg.dataFile."flatpak/overrides/org.vinegarhq.Sober".text = ''
        [Context]
        sockets=!wayland;x11;
      '';

      # Shadow flatpak's exported entry (same desktop id) so every launcher path
      # goes through GameMode. gamemoderun registers from this host process; the
      # sandbox strips LD_PRELOAD, so the game itself never sees the library.
      xdg.desktopEntries."org.vinegarhq.Sober" = {
        name = "Sober";
        comment = "Play Roblox on Linux";
        exec = "${pkgs.gamemode}/bin/gamemoderun ${pkgs.flatpak}/bin/flatpak run org.vinegarhq.Sober %u";
        icon = "org.vinegarhq.Sober";
        terminal = false;
        categories = [ "Game" ];
        mimeType = [
          "x-scheme-handler/roblox"
          "x-scheme-handler/roblox-player"
        ];
      };
    };
  };
}
