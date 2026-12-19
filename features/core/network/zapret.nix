{ ... }:
{
  den.aspects.core.network.zapret.nixos = { lib, ... }: {
    services.proxy-suite.zapret = {
      enable = true;
      # zapret2 keeps the strategy that works for each blocked site.
      # z2k provides per-category strategies, the full RKN list and its own defaults.
      engine = "zapret2";
      zapret2.strategySource = "z2k";
    };

    # z2k's Googlevideo profile references /tmp/z2k-gv-ips.txt, which exists only in the build sandbox.
    # The unit runs with PrivateTmp, so nfqws2 fails without the file.
    # Recreate the unroutable placeholder entries in the unit's /tmp before the generated preStart.
    systemd.services.proxy-suite-zapret.preStart = lib.mkBefore ''
      printf '%s\n' '0.0.0.0/32' '::/128' > /tmp/z2k-gv-ips.txt
    '';
  };
}
