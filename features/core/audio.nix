{ ... }:
{
  den.aspects.audio.nixos = { ... }: {
    services.pipewire.enable = true;
    # cava and pamixer use the Pulse server.
    services.pipewire.pulse.enable = true;
  };

  den.aspects.pamixer.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.pamixer ];
  };

  den.aspects.wireplumber.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.wireplumber ];
  };
}
