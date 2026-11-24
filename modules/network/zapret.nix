{ ... }:
{
  den.aspects.zapret.nixos = { lib, ... }: {
    services.proxy-suite.zapret = {
      enable = true;
      # zapret2 is the engine that learns blocked sites and keeps the strategy that
      # works for each; z2k is the source whose strategies rotate per category and
      # whose site lists include the full RKN list. autoHostlist, extendedDetection,
      # stallRotation and strategyLog are on by default and left to it.
      engine = "zapret2";
      zapret2.strategySource = "z2k";
    };

    # z2k's Googlevideo IP-substitution profile emits
    # --ipset=/tmp/z2k-gv-ips.txt from the generator, which creates that file in
    # the build sandbox's /tmp. At runtime the path is absent (and the unit runs
    # with PrivateTmp), so nfqws2 refuses to start. The sentinels it writes are
    # unroutable placeholders: recreate them in the unit's own /tmp before the
    # generated pre-start runs, keeping the profile inert rather than fatal.
    systemd.services.proxy-suite-zapret.preStart = lib.mkBefore ''
      printf '%s\n' '0.0.0.0/32' '::/128' > /tmp/z2k-gv-ips.txt
    '';
  };
}
