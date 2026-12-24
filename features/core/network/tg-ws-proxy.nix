{ den, ... }:
{
  den.aspects.core.network.tg-ws-proxy = {
    includes = [
      den.aspects.core.network.proxy-suite
      den.aspects.core.security.secrets
    ];

    nixos =
      { config, host, ... }:
      {
        # Generate the MTProto secret with openssl rand -hex 16.
        sops.secrets."mtproto_ws_proxy_secret" = {
          owner = host.primaryUser;
          mode = "0400";
        };

        services.proxy-suite.tgWsProxy = {
          enable = true;
          secretFile = config.sops.secrets."mtproto_ws_proxy_secret".path;
        };
      };
  };
}
