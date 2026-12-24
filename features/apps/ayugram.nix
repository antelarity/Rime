{ ... }:
{
  den.aspects.apps.ayugram.homeManager =
    { pkgs, ... }:
    let
      ayugram = pkgs.ayugram-desktop;
      python = pkgs.python3.withPackages (ps: [ ps.cryptography ]);
      proxyPatcher = pkgs.writeScriptBin "ayugram-proxy" ''
        #!${python}/bin/python3
        ${builtins.readFile ./ayugram-proxy.py}
      '';
      wrapper = pkgs.writeShellScript "AyuGram" ''
        set -eu

        ayugram="${ayugram}"

        running() {
          for exe in /proc/[0-9]*/exe; do
            target="$(readlink "$exe" 2>/dev/null || true)"
            case "$target" in
              */bin/.AyuGram-wrapped|*/bin/AyuGram) return 0 ;;
            esac
          done
          return 1
        }

        if ! running; then
          "${proxyPatcher}/bin/ayugram-proxy" \
            "''${XDG_DATA_HOME:-$HOME/.local/share}/AyuGramDesktop/tdata/settingss" \
            "/run/secrets/mtproto_ws_proxy_secret" || true
        fi

        exec "$ayugram/bin/AyuGram" "$@"
      '';
      wrappedAyuGram = pkgs.symlinkJoin {
        name = "ayugram-desktop-${ayugram.version}";
        paths = [ ayugram ];
        postBuild = ''
          rm "$out/bin/AyuGram"
          cp ${wrapper} "$out/bin/AyuGram"
          chmod +x "$out/bin/AyuGram"
        '';
      };
    in
    {
      home.packages = [ wrappedAyuGram ];
    };
}
