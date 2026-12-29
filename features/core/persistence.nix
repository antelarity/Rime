{ den, inputs, ... }:
{
  flake-file.inputs.impermanence = {
    url = "github:nix-community/impermanence";
    inputs.nixpkgs.follows = "nixpkgs";
    inputs.home-manager.follows = "home-manager";
  };

  den.aspects.core.persistence.nixos = { ... }: {
    imports = [ inputs.impermanence.nixosModules.impermanence ];

    environment.persistence."/persist" = {
      hideMounts = true;
      directories = [
        "/etc/NetworkManager/system-connections"
        "/var/lib/NetworkManager"
        "/var/lib/flatpak"
        "/var/lib/nihil/greeter"
        "/var/lib/nixos"
        "/var/lib/private/ollama"
        "/var/lib/systemd"
        "/var/log"
      ];
      files = [ "/etc/machine-id" ];
    };
  };
}
