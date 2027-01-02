{ den, ... }:
{
  den.aspects.core.network.xrat = {
    includes = [
      den.aspects.core.security.secrets
      den.aspects.desktop.stylix
    ];

    nixos =
      { config, pkgs, ... }:
      let
        colors = config.lib.stylix.colors.withHashtag;
        xratPkg =
          let
            lib = pkgs.lib;

            hexToRgb =
              hex:
              let
                h = lib.removePrefix "#" hex;
                byte = i: lib.fromHexString (builtins.substring i 2 h);
              in
              "Color::Rgb(${toString (byte 0)}, ${toString (byte 2)}, ${toString (byte 4)})";

            # stylix colors are dynamic, so template the palette patch
            colorNames = [
              "base00"
              "base02"
              "base03"
              "base04"
              "base05"
              "base06"
              "base07"
            ];
            themePatch = pkgs.writeText "xrat-theme.patch" (
              lib.replaceStrings (map (name: "@${name}@") colorNames) (map (
                name: hexToRgb colors.${name}
              ) colorNames) (builtins.readFile ./xrat-theme.patch.in)
            );
          in
          pkgs.rustPlatform.buildRustPackage {
            pname = "xrat";
            version = "unstable";

            src = pkgs.fetchFromGitHub {
              owner = "mhyrzt";
              repo = "xrat";
              rev = "be5dfb321968678ae7c7cce60ab26897ae58ea3a";
              hash = "sha256-zbaBmhW1KPag2JBGtATyARbMxGab/inNIg+3D5Nasxk=";
            };

            patches = [
              ./xrat.patch
              themePatch
            ];

            cargoHash = "sha256-MLcRryLJyLWJs4OFgJUjhwwqf3Liw3vigzocWn+5TQ0=";

            nativeBuildInputs = with pkgs; [
              pkg-config
            ];

            buildInputs = with pkgs; [
              aws-lc
              openssl
              sqlite
            ];

            doCheck = false;

            meta = {
              description = "Rust CLI/TUI proxy manager for Xray-core, V2Ray-core, and sing-box";
              homepage = "https://github.com/mhyrzt/xrat";
              license = pkgs.lib.licenses.mit;
              mainProgram = "xrat";
              platforms = pkgs.lib.platforms.linux;
            };
          };
      in
      {
        environment.variables = {
          XRAY_LOCATION_ASSET = "${pkgs.xray-rules-dat}/share/v2ray";
          V2RAY_LOCATION_ASSET = "${pkgs.xray-rules-dat}/share/v2ray";
        };

        security.wrappers = {
          xrat = {
            source = "${xratPkg}/bin/xrat";
            capabilities = "cap_net_admin,cap_net_bind_service+ep";
            owner = "root";
            group = "root";
          };
          xray = {
            source = "${pkgs.xray}/bin/.xray-wrapped";
            capabilities = "cap_net_admin,cap_net_bind_service+ep";
            owner = "root";
            group = "root";
          };
          sing-box = {
            source = "${pkgs.sing-box}/bin/sing-box";
            capabilities = "cap_net_admin,cap_net_bind_service+ep";
            owner = "root";
            group = "root";
          };
        };
      };

    homeManager =
      {
        config,
        lib,
        pkgs,
        user,
        ...
      }:
      let
        secretPath = config.sops.secrets."vpn_subscription_url".path;
        importScript = pkgs.writeShellScript "xrat-import-subscription" ''
          set -euo pipefail
          secret_file=${lib.escapeShellArg secretPath}
          if [[ ! -r "$secret_file" ]]; then
            echo "xrat-import-subscription: cannot read $secret_file" >&2
            exit 1
          fi
          exec /run/wrappers/bin/xrat import "$(<"$secret_file")"
        '';
      in
      {
        sops.secrets = lib.mkIf (user.secretsFile != null) {
          "vpn_subscription_url" = { };
        };

        home.packages = [
          pkgs.xray
          pkgs.sing-box
          (pkgs.writeShellScriptBin "xratui" ''exec /run/wrappers/bin/xrat tui "$@"'')
        ];

        systemd.user.services.xrat-subscription = lib.mkIf (user.secretsFile != null) {
          Unit = {
            Description = "Import the Xrat subscription declared in sops";
            Requires = [ "sops-nix.service" ];
            After = [ "sops-nix.service" ];
          };
          Service = {
            Type = "oneshot";
            ExecStart = "${importScript}";
            Restart = "on-failure";
            RestartSec = 5;
          };
          Install.WantedBy = [ "default.target" ];
        };
      };
  };
}
