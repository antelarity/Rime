{ pkgs, ... }:
{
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
    mimeType = [ "x-scheme-handler/roblox" "x-scheme-handler/roblox-player" ];
  };
}