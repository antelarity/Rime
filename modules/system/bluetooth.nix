{ ... }:
{
  flake.aspects.bluetooth.nixos = { ... }: {
    # No Bluetooth hardware here; the stack would only add a dead service.
    hardware.bluetooth.enable = false;
  };
}
