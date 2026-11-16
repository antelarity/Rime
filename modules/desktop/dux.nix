{ ... }:
{
  flake.aspects.dux.homeManager = { inputs, ... }: {
    imports = [
      inputs.dux-calendar.homeModules.dank-calendar
      inputs.dux-files.homeModules.dux-files
      inputs.dux-search.homeModules.dsearch
    ];

    programs.dank-calendar = {
      enable = true;
      systemd.enable = true;
    };

    programs.dsearch.enable = true;

    programs.dux-files = {
      enable = true;
      systemd.enable = true;
    };
    xdg.mimeApps.defaultApplications."inode/directory" = "dev.duxlabs.files.desktop";
  };
}
