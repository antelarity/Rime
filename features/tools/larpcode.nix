{ den, ... }:
{
  den.aspects.tools.larpcode = {
    includes = [
      den.aspects.core.security.secrets
      den.aspects.tools.free-search-mcp
    ];

    homeManager =
      {
        lib,
        pkgs,
        user,
        ...
      }:
      let
        polzaModels = lib.importJSON ./polza-models.json;
        # larpcode generates a torrc without bridge support; append a snowflake transport.
        larpcode-tor = pkgs.writeShellScriptBin "larpcode-tor" ''
          set -euo pipefail
          args=("$@")
          torrc=""
          bridged=""
          for ((i = 0; i < ''${#args[@]}; i++)); do
            if [[ "''${args[i]}" == "-f" && $((i + 1)) -lt ''${#args[@]} ]]; then
              torrc="''${args[i + 1]}"
              bridged="''${torrc}.larpcode"
              args[i + 1]="$bridged"
            fi
          done
          if [[ -z "$torrc" ]]; then
            exec ${pkgs.tor}/bin/tor "$@"
          fi
          {
            cat "$torrc"
            printf '%s\n' \
              'UseBridges 1' \
              'ClientTransportPlugin snowflake exec ${pkgs.snowflake}/bin/client' \
              'Bridge snowflake 192.0.2.3:80 2B280B23E1107BB62ABFC40DDCC8824814F80A72 fingerprint=2B280B23E1107BB62ABFC40DDCC8824814F80A72 url=https://1098762253.rsc.cdn77.org/ fronts=app.datapacket.com,www.datapacket.com ice=stun:stun.epygi.com:3478,stun:stun.uls.co.za:3478,stun:stun.telnyx.com:3478,stun:stun.hot-chilli.net:3478,stun:stun.fitauto.ru:3478,stun:stun.m-online.net:3478 utls-imitate=hellorandomizedalpn'
          } > "$bridged"
          exec ${pkgs.tor}/bin/tor "''${args[@]}"
        '';
        larpcode = pkgs.stdenvNoCC.mkDerivation rec {
          pname = "larpcode";
          version = "1.1.1";
          src = pkgs.fetchurl {
            url = "https://github.com/Tazmyan/LarpCode/releases/download/v${version}/larpcode-linux-x64";
            hash = "sha256-kVecm8iiT2yihJkzDPDqy5Df6Fp6McdEgg0Ofuq52cs=";
          };
          nativeBuildInputs = [
            pkgs.autoPatchelfHook
            pkgs.makeWrapper
          ];
          buildInputs = [
            pkgs.stdenv.cc.cc.lib
            pkgs.snowflake
            pkgs.tor
            pkgs.usque
            pkgs.wgcf
            pkgs.wireproxy
            pkgs.curl-impersonate
            pkgs.wayland
            pkgs.libxcb
          ];
          dontBuild = true;
          dontStrip = true;
          dontUnpack = true;
          installPhase = ''
            runHook preInstall
            install -Dm755 "$src" "$out/libexec/larpcode"
            makeWrapper "$out/libexec/larpcode" "$out/bin/larpcode" \
              --set LARPCODE_WIREPROXY_BIN "${pkgs.wireproxy}/bin/wireproxy" \
              --set LARPCODE_WGCF_BIN "${pkgs.wgcf}/bin/wgcf" \
              --set LARPCODE_USQUE_BIN "${pkgs.usque}/bin/usque" \
              --set LARPCODE_TOR_BIN "${larpcode-tor}/bin/larpcode-tor" \
              --set LARPCODE_CURL_IMPERSONATE "${pkgs.curl-impersonate}/bin/curl-impersonate" \
              --prefix LD_LIBRARY_PATH : "${pkgs.lib.makeLibraryPath [ pkgs.wayland pkgs.libxcb ]}"
            runHook postInstall
          '';
          meta = {
            description = "AI coding CLI with app-scoped WARP/Tor egress rotation";
            homepage = "https://github.com/Tazmyan/LarpCode";
            license = lib.licenses.mit;
            mainProgram = "larpcode";
          };
        };
      in
      {
        sops.secrets = lib.mkIf (user.secretsFile != null) {
          "ai_api_key" = { };
        };

        home.packages = [
          pkgs.mcp-nixos
          larpcode
        ];

        # nixpkgs usque predates larpcode's pinned 5.0.0; wireguard uses matching nixpkgs helpers.
        # larpcode still reads opencode config and data directory names upstream.
        xdg.dataFile."opencode/larpcode-settings.json".text = builtins.toJSON {
          egress = "direct";
          warpProtocol = "wireguard";
          autoRotate = true;
          resumeAfterRotation = true;
        };

        xdg.configFile."opencode/opencode.json".text = builtins.toJSON {
          "$schema" = "https://opencode.ai";
          model = "opencode/deepseek-v4.1-flash-free";
          providers.polza = {
            name = "Polza";
            package = "@opencode/ai/providers/openai-compatible";
            settings = {
              baseURL = "{env:POLZA_BASE_URL}";
              apiKey = "{file:~/.config/sops-nix/secrets/ai_api_key}";
            };
            models = polzaModels;
          };
          plugins = [
            "@tarquinen/opencode-dcp@latest"
          ];

          # last match wins: allow everything without prompts, deny built-in web tools in favor of free-search-mcp.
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
