{ ... }:
{
  flake.aspects.auth.nixos = { ... }: {
    # pwfeedback echoes asterisks for each typed password character.
    security.sudo.extraConfig = ''Defaults pwfeedback'';

    security.polkit.enable = true;
  };
}
