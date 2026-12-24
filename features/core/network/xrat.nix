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
                  "crates/xrat-app/src/app/services/testing/settings/resolve.rs",
                  "    let mut gen_options =\n        crate::app::services::runtime_tuning::build_xray_gen_options(&app_config.runtime);\n",
                  "    let mut gen_options =\n        crate::app::services::runtime_tuning::build_xray_gen_options(&app_config.runtime);\n    if gen_options.interface.is_none() && app_config.runtime.tun.enabled {\n        gen_options.interface =\n            default_physical_interface(&app_config.runtime.tun.interface_name);\n    }\n",
                  1,
              )
              resolve = Path("crates/xrat-app/src/app/services/testing/settings/resolve.rs")
              resolve.write_text(
                  resolve.read_text()
                  + """
              /// Managed TUN capture routes all non-loopback traffic into tun-in. Probe
              /// processes have no TUN inbound, so bind them to the physical default
              /// interface. Otherwise their proxy connection loops back into the TUN and
              /// real-delay checks time out.
              fn default_physical_interface(exclude: &str) -> Option<String> {
                  let routes = std::fs::read_to_string("/proc/net/route").ok()?;
                  routes
                      .lines()
                      .skip(1)
                      .filter_map(|line| {
                          let fields: Vec<_> = line.split_whitespace().collect();
                          if fields.len() < 8
                              || fields[1] != "00000000"
                              || fields[7] != "00000000"
                              || fields[0] == exclude
                              || fields[0] == "lo"
                          {
                              return None;
                          }
                          let flags = u32::from_str_radix(fields[3], 16).ok()?;
                          if flags & 1 == 0 {
                              return None;
                          }
                          let metric = fields[6].parse::<u32>().ok()?;
                          Some((metric, fields[0].to_string()))
                      })
                      .min_by_key(|(metric, _)| *metric)
                      .map(|(_, interface)| interface)
              }
              """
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
      in
      {
        sops.secrets = lib.mkIf (user.secretsFile != null) {
          "vpn_subscription_url" = { };
        };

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
