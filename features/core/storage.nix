{ ... }:
{
  den.schema.host.imports = [
    ({ lib, ... }: {
      options = {
        fileSystems = lib.mkOption {
          type = lib.types.attrsOf lib.types.anything;
          default = { };
          description = "Filesystem mount definitions for the host.";
        };

        swapDevices = lib.mkOption {
          type = lib.types.listOf lib.types.anything;
          default = [ ];
          description = "Swap device definitions for the host.";
        };
      };
    })
  ];

  den.aspects.core.storage.nixos =
    {
      host,
      lib,
      pkgs,
      ...
    }:
    let
      btrfsMounts = lib.any (fs: fs.fsType == "btrfs") (lib.attrValues host.fileSystems);
    in
    {
      inherit (host) fileSystems swapDevices;

      environment.systemPackages = lib.optionals btrfsMounts [ pkgs.btrfs-progs ];
      services.btrfs.autoScrub.enable = btrfsMounts;

      # the file manager and gtk portals need removable-media backends
      services.udisks2.enable = true;
      services.gvfs.enable = true;
    };
}
