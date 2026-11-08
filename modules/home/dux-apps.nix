{ ... }:
{
  # dux apps suite (files, calendar, search)
  programs.dank-calendar = {
    enable = true;
    systemd.enable = true;
  };

  programs.dsearch.enable = true;

  # dux files
  programs.dux-files = {
    enable = true;
    systemd.enable = true;
  };
  xdg.mimeApps.defaultApplications."inode/directory" = "dev.duxlabs.files.desktop";
}