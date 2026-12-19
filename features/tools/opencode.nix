{ ... }:
{
  den.aspects.tools.opencode = {
    homeManager =
      { lib, pkgs, ... }:
      let
        xratHttpBridgeConfig = pkgs.writeText "opencode-xrat-http-proxy.json" (
          builtins.toJSON {
            log.loglevel = "warning";
            inbounds = [
              {
                tag = "http-in";
                listen = "127.0.0.1";
                port = 18100;
                protocol = "http";
                settings.allowTransparent = false;
              }
            ];
            outbounds = [
              {
                tag = "socks-out";
                protocol = "socks";
                settings.servers = [
                  {
                    address = "127.0.0.1";
                    port = 18200;
                  }
                ];
              }
            ];
          }
        );
      in
      {
        home.packages = [
          pkgs.opencode
          pkgs.mcp-nixos
        ];

        # The plugin only accepts HTTP proxies. Bridge to xrat's local SOCKS5 endpoint.
        xdg.configFile."opencode/free-proxy-router.json".text = builtins.toJSON {
          httpProxy = "http://127.0.0.1:18100";
          maxRetries = 10;
          backoffMs = 1000;
          maxBackoffMs = 15000;
          alwaysOnProxy = false;
        };

        systemd.user.services.opencode-xrat-proxy = {
          Unit.Description = "HTTP proxy bridge to xrat SOCKS5 endpoint";
          Service = {
            ExecStart = "${lib.getExe pkgs.xray} run -c ${xratHttpBridgeConfig}";
            Restart = "on-failure";
            RestartSec = 2;
          };
          Install.WantedBy = [ "default.target" ];
        };

        xdg.configFile."opencode/opencode.json".text = builtins.toJSON {
          "$schema" = "https://opencode.ai";
          plugins = [
            "@tarquinen/opencode-dcp@latest"
            "opencode-free-proxy-router@latest"
          ];

          # Last match wins: allow everything without prompts, deny built-in web tools in favor of free-search-mcp.
          permissions = [
            {
              action = "*";
              resource = "*";
              effect = "allow";
            }
            {
              action = "webfetch";
              resource = "*";
              effect = "deny";
            }
            {
              action = "websearch";
              resource = "*";
              effect = "deny";
            }
          ];

          mcp = {
            timeout = {
              startup = 30000;
              catalog = 30000;
              execution = 150000;
            };
            servers = {
              nixos = {
                type = "local";
                command = [ (lib.getExe pkgs.mcp-nixos) ];
              };
              search = {
                type = "local";
                command = [ "free-search-mcp" ];
              };
            };
          };
        };
      };
  };
}
