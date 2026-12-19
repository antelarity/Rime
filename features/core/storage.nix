{ ... }:
{
  # Host-specific mounts live in hosts/.
  den.aspects.core.storage.nixos = { ... }: {
    # The file manager and GTK portals need removable-media backends.
    services.udisks2.enable = true;
    services.gvfs.enable = true;
  };
}
