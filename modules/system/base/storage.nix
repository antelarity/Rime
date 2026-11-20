{ ... }:
{
  flake.aspects.storage.nixos = { ... }: {
    # Secondary drive; never format it.
    fileSystems."/mnt/data" = {
      device = "/dev/disk/by-uuid/066b2e5b-dc66-40a1-b45f-c319335b7d87";
      fsType = "ext4";
      options = [ "nofail" "users" ];
    };
    systemd.tmpfiles.rules = [
      "d /mnt/data 0755 root root -"
    ];

    # Removable-media backends for Dux Files.
    services.udisks2.enable = true;
    services.gvfs.enable = true;
  };
}
