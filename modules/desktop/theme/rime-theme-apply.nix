{ ... }:
{
  den.aspects.rime-theme.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.rime.theme;
      palette = cfg.palette;

      # Embed the registry at Nix-eval time. App payloads fall back to the palette
      # entry of the same name when the app does not supply its own fragment.
      appsJson = builtins.toJSON (
        lib.mapAttrs (name: v: {
          inherit (v) write reload;
          dark = if v.dark == "" then (palette.dark.${name} or "") else v.dark;
          light = if v.light == "" then (palette.light.${name} or "") else v.light;
        }) cfg.apps
      );

      package = pkgs.writeShellApplication {
        name = "rime-theme-apply";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.jq
          pkgs.procps
        ];
        text = ''
          usage() { printf 'usage: rime-theme-apply [--ensure] [--toggle]\n' >&2; }
          err() { printf 'rime-theme-apply: %s\n' "$*" >&2; }

          state_home="''${XDG_STATE_HOME:-$HOME/.local/state}"
          state_dir="$state_home/rime"
          state_file="$state_dir/theme-mode"
          active="$state_dir/active"

          apps_json=${lib.escapeShellArg appsJson}

          read_mode() {
            local m
            m="$(cat "$state_file" 2>/dev/null || true)"
            case "$m" in
              dark|light) printf '%s\n' "$m" ;;
              *) printf 'dark\n' ;;
            esac
          }

          apply_theme() {
            local mode name write reload content gtk_theme icon_theme
            mode="$(read_mode)"
            mkdir -p "$active"

            while IFS= read -r name; do
              write="$(printf '%s' "$apps_json" | jq -r --arg n "$name" '.[$n].write')"
              reload="$(printf '%s' "$apps_json" | jq -r --arg n "$name" '.[$n].reload // ""')"

              case "$write" in
                relinquish)
                  ;;
                include|mkOutOfStoreSymlink)
                  content="$(printf '%s' "$apps_json" | jq -r --arg n "$name" --arg m "$mode" '.[$n][$m] // ""')"
                  printf '%s\n' "$content" > "$active/$name.conf"
                  ;;
                *)
                  err "unknown write mode '$write' for app '$name'"
                  exit 1
                  ;;
              esac

              if [ -n "$reload" ]; then
                eval "$reload" || true
              fi
            done < <(printf '%s' "$apps_json" | jq -r 'keys[]')

            if command -v gsettings >/dev/null 2>&1; then
              if [ "$mode" = dark ]; then
                gsettings set org.gnome.desktop.interface color-scheme prefer-dark
                icon_theme=${lib.escapeShellArg cfg.icons.dark}
                gtk_theme=${lib.escapeShellArg palette.dark.gtk.theme}
              else
                gsettings set org.gnome.desktop.interface color-scheme prefer-light
                icon_theme=${lib.escapeShellArg cfg.icons.light}
                gtk_theme=${lib.escapeShellArg palette.light.gtk.theme}
              fi
              gsettings set org.gnome.desktop.interface icon-theme "$icon_theme"
              gsettings set org.gnome.desktop.interface cursor-theme ${lib.escapeShellArg cfg.cursor.name}
              gsettings set org.gnome.desktop.interface cursor-size ${lib.escapeShellArg (toString cfg.cursor.size)}
              gsettings set org.gnome.desktop.interface gtk-theme "$gtk_theme"
            fi
          }

          ensure=0
          toggle=0
          for arg in "$@"; do
            case "$arg" in
              --ensure) ensure=1 ;;
              --toggle) toggle=1 ;;
              -h|--help) usage; exit 0 ;;
              *) usage; exit 2 ;;
            esac
          done

          mkdir -p "$state_dir"
          if [ "$ensure" = 1 ] && [ ! -f "$state_file" ]; then
            printf 'dark\n' > "$state_file"
          fi
          if [ "$toggle" = 1 ]; then
            current="$(cat "$state_file" 2>/dev/null || true)"
            case "$current" in
              light) printf 'dark\n' > "$state_file" ;;
              *) printf 'light\n' > "$state_file" ;;
            esac
          fi

          apply_theme
        '';
      };
    in
    {
      options.rime.theme.package = lib.mkOption {
        type = lib.types.package;
        readOnly = true;
        description = ''
          The rime-theme-apply script, exposed so consumers can invoke it without
          depending on the activation-time path.
        '';
      };

      config = {
        assertions = [
          {
            assertion = cfg.apps != { };
            message = ''
              rime.theme.apps is EMPTY at eval. kitty/cava registrations
              are not reaching the merged HM config. Check that the
              rime.theme.apps.<name> = {...} assignments are inside
              den.aspects.<name>.homeManager (not .nixos), and that those
              aspects are in hosts/rime/default.nix reuse list.
            '';
          }
        ];
        rime.theme.package = package;
        home.activation.rimeThemeSeed = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          $DRY_RUN_CMD ${package}/bin/rime-theme-apply --ensure
        '';
      };
    };
}
