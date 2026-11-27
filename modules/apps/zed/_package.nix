{ pkgs, config }:
# Zed resolves an openai_compatible provider's credential from
# <PROVIDER_ID>_API_KEY in its own process env ("polza" -> POLZA_API_KEY);
# keys in settings.json are ignored, and without a running Secret Service
# the keychain fails. Wrap the package so every launch path (CLI, desktop
# entry) gets the decrypted key. Only the runtime path is baked in, never
# the secret value. The local llama.cpp server accepts any key, so its
# placeholder is a literal.
#
# The wrapper also owns llama.cpp's lifetime: it starts the service on
# launch and stops it when Zed exits, so the local model is ready when
# it is selected. The llama-cpp aspect grants local active sessions a
# polkit rule for exactly these two units, so no prompt appears.
let
  # Shared with the llama-cpp aspect: single source for the unit names.
  llama = import ../../system/services/_llama-cpp-units.nix;
in
pkgs.symlinkJoin {
  name = "zed-editor-polza";
  paths = [ pkgs.zed-editor ];
  preferLocalBuild = true;
  postBuild = ''
    rm $out/bin/zeditor
    cat > $out/bin/zeditor <<'EOF'
    #!${pkgs.runtimeShell}
    export POLZA_API_KEY="$(${pkgs.coreutils}/bin/cat ${
      config.sops.secrets."polza_api_key".path
    } 2>/dev/null)"
    export LLAMACPP_API_KEY=local

    cleanup() {
      ${pkgs.systemd}/bin/systemctl stop ${llama.proxy}.service \
        ${llama.server}.service >/dev/null 2>&1 || true
    }
    trap cleanup EXIT INT TERM HUP

    ${pkgs.systemd}/bin/systemctl start ${llama.server}.service >/dev/null 2>&1 || true

    "${pkgs.zed-editor}/bin/zeditor" "$@"
    EOF
    chmod +x $out/bin/zeditor
  '';
}
