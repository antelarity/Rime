{ ... }:
{
  # host-specific mounts live in hosts/.
  den.aspects.core.storage.nixos = { ... }: {
    # the file manager and gtk portals need removable-media backends.
    services.udisks2.enable = true;
    services.gvfs.enable = true;
  };
}
