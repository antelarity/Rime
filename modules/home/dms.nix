{ pkgs, lib, config, ... }:

let
  # Wallpapers are added to the checkout by hand, so the shell must read the
  # writable source tree, never the read-only store copy (its path also changes
  # on every edit). The home prefix comes from home.homeDirectory.
  wallpaperDir = "${config.home.homeDirectory}/nix-config/assets/wallpapers";

  # The seed JSON stays the plain-data source; only the checkout path is
  # injected so the absolute path has a single source of truth.
  dmsSessionSeed = pkgs.writeText "dms-session-seed.json" (builtins.toJSON (
    (builtins.fromJSON (builtins.readFile ../../config/dms/session.seed.json)) // {
      wallpaperCyclingFolderPath = wallpaperDir;
    }
  ));
in
{
  # settings is config: plain JSON in the repo, linked read-only from the store,
  # so the GUI can read it but never persist an edit. session is runtime state
  # (wallpaper, lock-screen positions, launcher history) and is deliberately NOT
  # declared here: a `session` option would link it read-only again and kill hot
  # swapping. ../../config/dms/session.seed.json is only the first-boot seed.
  programs.dank-material-shell = {
    enable = true;
    systemd.enable = true;
    settings = builtins.fromJSON (builtins.readFile ../../config/dms/settings.json);
    niri.includes = {
      enable = true;
      override = true;
      originalFileName = "hm";
      # No "layout": gaps, border and focus-ring are owned by
      # programs.niri.settings. DMS still writes dms/layout.kdl, but nothing
      # includes it.
      filesToInclude = [
        "alttab"
        "binds-next"
        "binds"
        "colors"
        "cursor"
        "outputs"
        "windowrules"
        "wpblur"
      ];
    };
  };

  # The core snapshots NetworkManager state once, then subscribes to D-Bus;
  # a connection that finishes in that gap leaves the wifi widget stuck on
  # "disconnected". Hold startup until NM has an activated connection.
  # The leading "-" makes a 30s timeout non-fatal (no network still starts DMS).
  systemd.user.services.dms.Service.ExecStartPre = [
    "-${pkgs.networkmanager}/bin/nm-online -q -t 30"
  ];

  # Replace the store symlink left by the previous generation with a real file;
  # once it exists, DMS owns it. Only the seed is copied here.
  home.activation.dmsSessionSeed = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    dmsSession="$HOME/.local/state/dms/session.json"
    if [ ! -e "$dmsSession" ] || [ -L "$dmsSession" ]; then
      run mkdir -p "$HOME/.local/state/dms"
      run rm -f "$dmsSession"
      run ${pkgs.coreutils}/bin/install -m644 ${dmsSessionSeed} "$dmsSession"
    fi
  '';

  # The wallpaper folder is config, not DMS state (the settings GUI is
  # disabled), so pin that single key even in an already-owned session.json
  # instead of forcing the user to discard it for the seed to apply.
  home.activation.dmsWallpaperDir = lib.hm.dag.entryAfter [ "dmsSessionSeed" ] ''
    dmsSession="$HOME/.local/state/dms/session.json"
    currentDir="$(${pkgs.jq}/bin/jq -r '.wallpaperCyclingFolderPath // ""' "$dmsSession")"
    if [ "$currentDir" != ${lib.escapeShellArg wallpaperDir} ]; then
      run ${pkgs.jq}/bin/jq --arg dir ${lib.escapeShellArg wallpaperDir} \
        '.wallpaperCyclingFolderPath = $dir' "$dmsSession" > "$dmsSession.new"
      run ${pkgs.coreutils}/bin/install -m644 "$dmsSession.new" "$dmsSession"
      run rm -f "$dmsSession.new"
    fi
  '';

  # Settings access: the launcher plugin and the control-center widget are off in
  # ../../config/dms/settings.json. DMS ships its Mod+Comma bind in the runtime
  # generated binds.kdl, which nothing declarative owns, so drop that block here.
  home.activation.dmsDropSettingsBind = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    dmsBinds="$HOME/.config/niri/dms/binds.kdl"
    if [ -f "$dmsBinds" ] && grep -q 'Mod+Comma hotkey-overlay-title="Settings"' "$dmsBinds"; then
      run ${pkgs.gnused}/bin/sed -i '/Mod+Comma hotkey-overlay-title="Settings" {/,/^    }$/d' "$dmsBinds"
    fi
  '';
}