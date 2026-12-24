{ den, ... }:
{
  den.aspects.core.network.zapret = {
    includes = [ den.aspects.core.network.proxy-suite ];

    nixos = { lib, ... }: {
      services.proxy-suite.zapret = {
        enable = true;
        engine = "zapret2";
        zapret2.strategySource = "z2k";
      };

      networking.nftables = {
        enable = true;
        tables.zapret-bypass-tun = {
          family = "inet";
          content = ''
            chain postrouting {
              type filter hook postrouting priority srcnat - 1; policy accept;
              oifname "xrat0" meta mark set meta mark or 0x40000000
            }
          '';
        };
      };

      systemd.services.proxy-suite-zapret.preStart = lib.mkBefore ''
        printf '%s\n' '0.0.0.0/32' '::/128' > /tmp/z2k-gv-ips.txt
      '';
    };
  };
}
