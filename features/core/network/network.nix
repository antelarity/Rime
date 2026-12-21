{ ... }:
{
  den.aspects.core.network.network.nixos = { ... }: {
    networking.networkmanager = {
      enable = true;
      dns = "systemd-resolved";
    };

    networking.nameservers = [
      "1.1.1.1"
      "9.9.9.9"
    ];

    services.resolved = {
      enable = true;
      settings.Resolve = {
        DNSOverTLS = "false";
        FallbackDNS = [
          "1.0.0.1"
          "149.112.112.112"
        ];
      };
    };
  };
}
