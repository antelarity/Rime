{ ... }:
{
  den.aspects.core.network.tg-ws-proxy.nixos = { config, ... }: {
    services.proxy-suite.tgWsProxy = {
      enable = true;
      # Read the MTProto secret from sops. Generate it with openssl rand -hex 16.
      secretFile = config.sops.secrets."mtproto_ws_proxy_secret".path;
    };
  };
}
