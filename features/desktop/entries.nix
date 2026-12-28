{ lib, ... }:
{
  den.aspects.desktop.entries.homeManager = {
    xdg.dataFile = {
      # micro is a terminal editor and has no use for a launcher entry.
      "applications/micro.desktop".text = ''
        [Desktop Entry]
        Type=Application
        Name=Micro
        NoDisplay=true
      '';

      # nihil hides kitty.desktop, so replace its stub with the real entry.
      "applications/kitty.desktop".text = lib.mkForce ''
        [Desktop Entry]
        Version=1.0
        Type=Application
        Name=kitty
        GenericName=Terminal emulator
        Comment=Fast, feature-rich, GPU based terminal
        TryExec=kitty
        StartupNotify=true
        Exec=kitty
        Icon=kitty
        Categories=System;TerminalEmulator;
        X-TerminalArgExec=--
        X-TerminalArgTitle=--title
        X-TerminalArgAppId=--class
        X-TerminalArgDir=--working-directory
        X-TerminalArgHold=--hold
      '';

      # btop++ is a terminal tool and has no use for a launcher entry.
      "applications/btop.desktop".text = ''
        [Desktop Entry]
        Type=Application
        Name=btop++
        NoDisplay=true
      '';

      # the nvidia x server settings gui is not used from the launcher.
      "applications/nvidia-settings.desktop".text = ''
        [Desktop Entry]
        Type=Application
        Name=NVIDIA X Server Settings
        NoDisplay=true
      '';

      # use the executable and icon theme entry instead of the store paths patched into helium.desktop.
      "applications/helium.desktop".text = ''
        [Desktop Entry]
        Type=Application
        Name=Helium
        GenericName=Web Browser
        Comment=Access the Internet
        Exec=helium %U
        Icon=helium
        Terminal=false
        StartupNotify=true
        Categories=Network;WebBrowser;
        MimeType=application/pdf;application/rdf+xml;application/rss+xml;application/xhtml+xml;application/xhtml_xml;application/xml;image/gif;image/jpeg;image/png;image/webp;text/html;text/xml;x-scheme-handler/http;x-scheme-handler/https;
        Actions=new-window;new-private-window;

        [Desktop Action new-window]
        Name=New Window
        Exec=helium

        [Desktop Action new-private-window]
        Name=New Incognito Window
        Exec=helium --incognito
      '';

      # keep libreoffice uri and extension handlers without the start center entry.
      "applications/startcenter.desktop".text = ''
        [Desktop Entry]
        Type=Application
        Name=LibreOffice
        GenericName=Office
        Exec=libreoffice %U
        Icon=libreoffice-startcenter
        Terminal=false
        NoDisplay=true
        Categories=Office;
        MimeType=application/vnd.openofficeorg.extension;x-scheme-handler/vnd.libreoffice.cmis;x-scheme-handler/vnd.sun.star.webdav;x-scheme-handler/vnd.sun.star.webdavs;x-scheme-handler/vnd.libreoffice.command;x-scheme-handler/ms-word;x-scheme-handler/ms-powerpoint;x-scheme-handler/ms-excel;x-scheme-handler/ms-visio;x-scheme-handler/ms-access;
        StartupNotify=true
        StartupWMClass=libreoffice-startcenter
      '';
    };
  };
}
