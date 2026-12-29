{ ... }:
{
  den.aspects.core.security.auth.nixos = { ... }: {
    # echo asterisks for typed sudo password characters; show funny insults on wrong password
    security.sudo.extraConfig = ''
      Defaults pwfeedback
      Defaults insults
    '';

    security.polkit.enable = true;

    # account state lives on tmpfs; keep users fully declarative
    users.mutableUsers = false;
  };
}
