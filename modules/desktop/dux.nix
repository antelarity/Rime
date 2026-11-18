{ inputs, ... }:
{
  flake.aspects.dux.homeManager = {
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

  flake-file.inputs.dux-calendar = {
    url = "github:duxlabs-dev/dux-calendar";
    inputs.nixpkgs.follows = "nixpkgs";
  };
  flake-file.inputs.dux-files = {
    url = "github:duxlabs-dev/dux-files";
    inputs.nixpkgs.follows = "nixpkgs";
  };
  flake-file.inputs.dux-search = {
    url = "github:duxlabs-dev/dux-search";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
