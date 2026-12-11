{ ... }:
{
  # Reusable storage services only. Machine-specific mounts (the /mnt/data
  # by-uuid entry, its tmpfiles rule) live with their host under hosts/.
  den.aspects.storage.nixos = { ... }: {
    # Removable-media backends for the file manager and GTK portals.
    services.udisks2.enable = true;
    services.gvfs.enable = true;
  };
}
