{ den, ... }:
{
  den.aspects.tools.larpcode = {
    includes = [
      den.aspects.core.security.secrets
      den.aspects.desktop.stylix
      den.aspects.tools.free-search-mcp
    ];

    homeManager =
      {
        config,
        lib,
        pkgs,
        user,
        ...
      }:
      let
        colors = config.lib.stylix.colors.withHashtag;
        polzaModels = lib.importJSON ./polza-models.json;
        themeName = "stylix";
        # new design format avoids categorizing the only chromatic token (red) as categorical accent.
        larpcodeTheme = builtins.toJSON {
          "$schema" = "https://opencode.ai/theme.json";
          base = {
            categorical = [ "neutral" ];
            text = {
              base = "$hue.neutral.200";
              muted = "$hue.neutral.400";
              faint = "$hue.neutral.500";
              action = {
                primary = {
                  base = "$text.base";
                  "$disabled" = "$hue.neutral.500";
                  "$focused" = "$hue.neutral.900";
                  "$selected" = "$hue.neutral.200";
                };
                secondary = {
                  base = "$text.muted";
                  "$hovered" = "$text.base";
                };
                destructive = {
                  base = "$hue.neutral.900";
                  "$disabled" = "$hue.neutral.400";
                };
              };
              formfield = {
                base = "$hue.neutral.200";
                "$hovered" = "$hue.neutral.200";
                "$focused" = "$hue.neutral.200";
                "$pressed" = "$hue.neutral.200";
                "$disabled" = "$hue.neutral.400";
                "$selected" = "$hue.neutral.200";
              };
              feedback = {
                error.base = colors.base08;
                warning.base = colors.base09;
                success.base = colors.base05;
                info.base = colors.base0C;
              };
            };
            background = {
              base = "$hue.neutral.800";
              raised = {
                base = "$hue.neutral.700";
                high = "$hue.neutral.600";
                max = "$hue.neutral.500";
              };
              action = {
                primary = {
                  base = "transparent";
                  "$hovered" = "$hue.neutral.700";
                  "$focused" = "$hue.neutral.200";
                  "$selected" = "transparent";
                };
                secondary.base = "transparent";
                destructive.base = colors.base08;
              };
              formfield.base = "$background.base";
              feedback = {
                error.base = "$background.base";
                warning.base = "$background.base";
                success.base = "$background.base";
                info.base = "$background.base";
              };
            };
            border.base = colors.base02;
            scrollbar.base = colors.base03;
            diff = {
              text = {
                added = colors.base05;
                removed = colors.base04;
                context = colors.base03;
                hunkHeader = colors.base03;
              };
              background = {
                added = colors.base01;
                removed = colors.base02;
                context = colors.base00;
              };
              highlight = {
                added = colors.base07;
                removed = colors.base0B;
              };
              lineNumber = {
                text = colors.base03;
                background = {
                  added = colors.base01;
                  removed = colors.base02;
                };
              };
            };
            syntax = {
              comment = colors.base03;
              keyword = colors.base07;
              function = colors.base06;
              variable = colors.base05;
              string = colors.base0E;
              number = colors.base09;
              type = colors.base0B;
              operator = colors.base0C;
              punctuation = colors.base0F;
            };
            markdown = {
              text = colors.base06;
              heading = colors.base07;
              link = colors.base09;
              linkText = colors.base05;
              code = colors.base05;
              blockQuote = colors.base03;
              emphasis = colors.base05;
              strong = colors.base07;
              horizontalRule = colors.base03;
              listItem = colors.base05;
              listEnumeration = colors.base04;
              image = colors.base09;
              imageText = colors.base04;
              codeBlock = colors.base05;
            };
            "@dialog" = {
              background = {
                base = "$background.raised.base";
                action.primary."$hovered" = "$background.raised.high";
              };
            };
          };
          dark.hue = {
            # map stylix grays onto nihil semantic levels: ink, muted, faint, surface, void.
            neutral = {
              "100" = colors.base07;
              "200" = colors.base06;
              "300" = colors.base0E;
              "400" = colors.base04;
              "500" = colors.base03;
              "600" = colors.base02;
              "700" = colors.base01;
              "800" = colors.base00;
              "900" = colors.base00;
            };
            accent = "$hue.neutral";
            interactive = "$hue.neutral";
          };
        };
        # larpcode generates a torrc without bridge support; tor merges this defaults file with it.
        larpcode-tor-defaults = pkgs.writeText "larpcode-tor-defaults" ''
          UseBridges 1
          ClientTransportPlugin snowflake exec ${pkgs.snowflake}/bin/client
          Bridge snowflake 192.0.2.3:80 2B280B23E1107BB62ABFC40DDCC8824814F80A72 fingerprint=2B280B23E1107BB62ABFC40DDCC8824814F80A72 url=https://1098762253.rsc.cdn77.org/ fronts=app.datapacket.com,www.datapacket.com ice=stun:stun.epygi.com:3478,stun:stun.uls.co.za:3478,stun:stun.telnyx.com:3478,stun:stun.hot-chilli.net:3478,stun:stun.fitauto.ru:3478,stun:stun.m-online.net:3478 utls-imitate=hellorandomizedalpn
        '';
        larpcode-tor =
          pkgs.runCommand "larpcode-tor"
            {
              nativeBuildInputs = [ pkgs.makeWrapper ];
            }
            ''
              mkdir -p $out/bin
              makeWrapper ${pkgs.tor}/bin/tor $out/bin/larpcode-tor \
                --add-flags "--defaults-torrc ${larpcode-tor-defaults}"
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
              --set OPENCODE_CLI_CONFIG_CONTENT ${
                lib.escapeShellArg (
                  builtins.toJSON {
                    theme = {
                      name = themeName;
                      mode = "dark";
                    };
                  }
                )
              } \
              --set LARPCODE_WIREPROXY_BIN "${pkgs.wireproxy}/bin/wireproxy" \
              --set LARPCODE_WGCF_BIN "${pkgs.wgcf}/bin/wgcf" \
              --set LARPCODE_USQUE_BIN "${pkgs.usque}/bin/usque" \
              --set LARPCODE_TOR_BIN "${larpcode-tor}/bin/larpcode-tor" \
              --set LARPCODE_CURL_IMPERSONATE "${pkgs.curl-impersonate}/bin/curl-impersonate" \
              --prefix LD_LIBRARY_PATH : "${
                pkgs.lib.makeLibraryPath [
                  pkgs.wayland
                  pkgs.libxcb
                ]
              }"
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

        xdg.configFile."opencode/themes/${themeName}.json".text = larpcodeTheme;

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
          commands.rotate-ip = {
            description = "Rotate the current WARP or Tor IP";
            template = "!`larpcode egress rotate`";
          };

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
