{ ... }:
{
  den.aspects.network.nixos = { ... }: {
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
        # 1. Encrypted Quad9 (DoT on port 853)
        # 2. Unencrypted Quad9 (plain port 53 if 853 is blocked)
        DNSOverTLS = "opportunistic";
        # 3. Cloudflare (if Quad9 is completely unreachable)
        # 4. Router/ISP DHCP DNS (automatically used by systemd-resolved if all above fail)
        FallbackDNS = [
          "1.1.1.1#cloudflare-dns.com"
          "1.0.0.1#cloudflare-dns.com"
        ];
      };
    };
  };
}
