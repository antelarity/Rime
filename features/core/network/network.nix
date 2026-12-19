{ ... }:
{
  den.aspects.core.network.network.nixos = { ... }: {
    networking.networkmanager = {
      enable = true;
      dns = "systemd-resolved";
    };

    networking.nameservers = [
      "9.9.9.9#dns.quad9.net"
      "149.112.112.112#dns.quad9.net"
      "2620:fe::fe#dns.quad9.net"
      "2620:fe::9#dns.quad9.net"
    ];

    services.resolved = {
      enable = true;
      settings.Resolve = {
        # systemd-resolved tries Quad9 over opportunistic DoT, then plain Quad9, then Cloudflare, then DHCP DNS.
        DNSOverTLS = "opportunistic";
        FallbackDNS = [
          "1.1.1.1#cloudflare-dns.com"
          "1.0.0.1#cloudflare-dns.com"
        ];
      };
    };
  };
}
