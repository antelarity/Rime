{ ... }:
let
  mkXrat =
    pkgs: colors:
    let
      lib = pkgs.lib;

      hexToRgb =
        hex:
        let
          h = lib.removePrefix "#" hex;
          byte = i: lib.fromHexString (builtins.substring i 2 h);
        in
        "Color::Rgb(${toString (byte 0)}, ${toString (byte 2)}, ${toString (byte 4)})";

      catppuccinPalette = ''
        Self::Catppuccin => ThemePalette {
            selection_foreground: ${hexToRgb colors.base06},
            background: ${hexToRgb colors.base00},
            foreground: ${hexToRgb colors.base05},
            accent: ${hexToRgb colors.base07},
            secondary: ${hexToRgb colors.base04},
            muted: ${hexToRgb colors.base03},
            success: ${hexToRgb colors.base05},
            failure: ${hexToRgb colors.base06},
            warning: ${hexToRgb colors.base04},
            download: ${hexToRgb colors.base04},
            upload: ${hexToRgb colors.base03},
            selection_background: ${hexToRgb colors.base02},
        },'';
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

      cargoHash = "sha256-MLcRryLJyLWJs4OFgJUjhwwqf3Liw3vigzocWn+5TQ0=";

      nativeBuildInputs = with pkgs; [
        pkg-config
        python3
      ];

      buildInputs = with pkgs; [
        aws-lc
        openssl
        sqlite
      ];

      doCheck = false;

      postPatch = ''
        python3 - <<'PY'
        from pathlib import Path

        def patch(path, old, new, count):
            p = Path(path)
            text = p.read_text()
            actual = text.count(old)
            if actual != count:
                raise SystemExit(f"{path}: expected {count} matches for {old!r}, found {actual}")
            p.write_text(text.replace(old, new))

        theme = Path("crates/xrat-app/src/tui/theme.rs")
        text = theme.read_text()
        start = text.index("            Self::Catppuccin => ThemePalette {")
        end = text.index("            Self::Dracula => ThemePalette {", start)
        replacement = """${catppuccinPalette}
        """
        theme.write_text(text[:start] + replacement + text[end:])

        patch(
            "crates/xrat-app/src/app/config/tui/selection.rs",
            "Self::Builtin(TuiTheme::Default)",
            "Self::Builtin(TuiTheme::Catppuccin)",
            1,
        )
        patch(
            "crates/xrat-app/src/app/config/tui.rs",
            "#[serde(default)]\n    pub transparent: bool,",
            '#[serde(default = "default_true")]\n    pub transparent: bool,',
            1,
        )
        patch(
            "crates/xrat-app/src/app/config/tui.rs",
            "#[serde(default)]\n    transparent: bool,",
            '#[serde(default = "default_true")]\n    transparent: bool,',
            1,
        )
        patch(
            "crates/xrat-app/src/app/config/tui.rs",
            "transparent: false,",
            "transparent: true,",
            2,
        )
        patch(
            "crates/xrat-app/src/app/commands/init_default_config.toml",
            '# theme = "default"',
            '# theme = "catppuccin"',
            1,
        )
        patch(
            "crates/xrat-app/src/app/commands/init_default_config.toml",
            "# transparent = false",
            "# transparent = true",
            1,
        )
        patch(
            "crates/xrat-app/src/app/commands/init_default_config.toml",
            "# [runtime.tun]\n# enabled = false",
            "[runtime.tun]\nenabled = true",
            1,
        )
        patch(
            "crates/xrat-app/src/app/config/defaults.rs",
            "pub const DEFAULT_TUN_ENABLED: bool = false;",
            "pub const DEFAULT_TUN_ENABLED: bool = true;",
            1,
        )
        patch(
            "crates/xrat-app/src/app/config/path_settings.rs",
            "#[derive(Clone, Debug, Default, Deserialize, PartialEq, Eq)]\n#[serde(default)]\npub struct PathSettings {\n    pub database: Option<PathBuf>,\n    pub xray: Option<PathBuf>,\n    pub v2ray: Option<PathBuf>,\n    pub sing_box: Option<PathBuf>,\n}",
            "#[derive(Clone, Debug, Deserialize, PartialEq, Eq)]\n#[serde(default)]\npub struct PathSettings {\n    pub database: Option<PathBuf>,\n    pub xray: Option<PathBuf>,\n    pub v2ray: Option<PathBuf>,\n    pub sing_box: Option<PathBuf>,\n}\n\nimpl Default for PathSettings {\n    fn default() -> Self {\n        Self {\n            database: None,\n            xray: Some(PathBuf::from(\"/run/wrappers/bin/xray\")),\n            v2ray: None,\n            sing_box: Some(PathBuf::from(\"/run/wrappers/bin/sing-box\")),\n        }\n    }\n}",
            1,
        )
        PY
      '';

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
  den.aspects.core.network.xrat = {
    nixos =
      { config, pkgs, ... }:
      let
        colors = config.lib.stylix.colors.withHashtag;
        xratPkg = mkXrat pkgs colors;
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
        ...
      }:
      let
        secretPath = config.sops.secrets."vpn_subscription_url".path;
      in
      {
        home.packages = [
          pkgs.xray
          pkgs.sing-box
          (pkgs.writeShellScriptBin "xratui" ''exec /run/wrappers/bin/xrat tui "$@"'')
          (pkgs.writeShellScriptBin "xrat-sync" ''
            set -euo pipefail
            secret_file=${lib.escapeShellArg secretPath}
            if [[ ! -r "$secret_file" ]]; then
              echo "xrat-sync: cannot read $secret_file" >&2
              exit 1
            fi
            exec /run/wrappers/bin/xrat import --name BlancVPN "$(<"$secret_file")"
          '')
        ];
      };
  };
}
