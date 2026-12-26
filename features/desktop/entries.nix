{ ... }:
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
