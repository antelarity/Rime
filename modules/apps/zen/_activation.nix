{
  lib,
  userChrome,
  userContent,
  matugenBoosts,
  userJs,
  fxAutoconfig,
}:
{
  # Zen names every profile directory per install ("<salt>.Default Profile") and
  # records it in ~/.zen/profiles.ini, so the path only exists at runtime — it
  # is discovered here, never declared here. profiles.ini is Zen-owned and only
  # read; a directory holding prefs.js counts even when it is not listed.
  zenProfiles = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    zen_root="$HOME/.zen"
    dirs=()
    seen=" "

    add() {
      case "$seen" in
        *" $1 "*) ;;
        *)
          seen="$seen$1 "
          dirs+=("$1")
          ;;
      esac
    }

    if [ -f "$zen_root/profiles.ini" ]; then
      while IFS= read -r line; do
        case "$line" in
          Path=*)
            path="''${line#Path=}"
            case "$path" in
              "") ;;
              /*) add "$path" ;;
              *) add "$zen_root/$path" ;;
            esac
            ;;
        esac
      done < "$zen_root/profiles.ini"
    fi

    # Profiles Zen kept around without (or before) registering them.
    for dir in "$zen_root"/*/; do
      if [ -f "$dir/prefs.js" ] || [ -f "$dir/times.json" ]; then
        add "''${dir%/}"
      fi
    done

    if [ ''${#dirs[@]} -eq 0 ]; then
      echo "zenProfiles: no profile yet, theming is linked on the next switch" >&2
    fi

    for profile in ''${dirs[@]+"''${dirs[@]}"}; do
      run mkdir -p "$profile/chrome/JS"
      run ln -sfn "${userChrome}" "$profile/chrome/userChrome.css"
      run ln -sfn "${userContent}" "$profile/chrome/userContent.css"
      run ln -sfn "${matugenBoosts}" "$profile/chrome/JS/matugen-boosts.uc.js"
      run ln -sfn "${userJs}" "$profile/user.js"

      # fx-autoconfig's bootstrap: config.js registers chrome/utils/chrome.manifest,
      # which is what makes chrome/JS/*.uc.js load.
      run rm -rf "$profile/chrome/utils"
      run ln -sfn "${fxAutoconfig}/profile/chrome/utils" "$profile/chrome/utils"
    done
  '';

  # Restarting DMS re-runs its Matugen pass, which rewrites dms/zen.css, so the
  # new palette is on screen right after `colmena apply`. A missing unit (first
  # install, no user session) must not fail the activation.
  reloadMatugen = lib.hm.dag.entryAfter [ "zenProfiles" ] ''
    run systemctl --user restart dms.service || true
  '';
}
