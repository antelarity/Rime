{ ... }:
{
  den.aspects.core.security.auth.nixos = { ... }: {
    # Echo asterisks for typed sudo password characters.
    security.sudo.extraConfig = "Defaults pwfeedback";

    security.polkit.enable = true;
  };
}
