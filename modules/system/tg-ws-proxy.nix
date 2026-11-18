{ ... }:
{
  flake.aspects.tg-ws-proxy.nixos = { config, ... }: {
    services.proxy-suite.tgWsProxy = {
      enable = true;
      # The MTProto secret (`openssl rand -hex 16`), read from sops rather than
      # written into the store.
      secretFile = config.sops.secrets."tg_ws_proxy_secret".path;
    };
  };
}
