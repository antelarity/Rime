{ ... }:
{
  # temporary DPI bypass for enma until xrat vpn works again
  den.aspects.core.network.zapret.nixos = { ... }: {
    services.zapret = {
      enable = true;
      whitelist = [
        "enma.lol"
        "api.enma.lol"
        "megaplay.buzz"
        "tryembed.site"
        "novuscloud.buzz"
        "code.jquery.com"
        "statlytic.net"
      ];
      params = [
        "--dpi-desync=fake,split2"
        "--dpi-desync-split-pos=2"
        "--dpi-desync-fake-tls-mod=sni=cdnjs.cloudflare.com,dupsid"
        "--dpi-desync-fooling=md5sig"
        "--dpi-desync-repeats=6"
        "--dpi-desync-autottl=2"
      ];
    };
  };
}
