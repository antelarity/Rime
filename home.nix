{ pkgs, lib, config, inputs, user, ... }:

let
  # ~/.zen only: nixpkgs forces MOZ_LEGACY_PROFILES=1; update if the profile resets.
  zenProfile = ".zen/jh5e32x2.Default Profile";

  # Wallpapers are added to the checkout by hand, so the shell must read the
  # writable source tree, never the read-only store copy (its path also changes
  # on every edit). The home prefix comes from home.homeDirectory.
  wallpaperDir = "${config.home.homeDirectory}/nix-config/assets/wallpapers";

  # The seed JSON stays the plain-data source; only the checkout path is
  # injected so the absolute path has a single source of truth.
  dmsSessionSeed = pkgs.writeText "dms-session-seed.json" (builtins.toJSON (
    (builtins.fromJSON (builtins.readFile ./config/dms/session.seed.json)) // {
      wallpaperCyclingFolderPath = wallpaperDir;
    }
  ));

  # Zed resolves an openai_compatible provider's credential from
  # <PROVIDER_ID>_API_KEY in its own process env ("polza" -> POLZA_API_KEY);
  # keys in settings.json are ignored, and without a running Secret Service
  # the keychain fails. Wrap the package so every launch path (CLI, desktop
  # entry) gets the decrypted key. Only the runtime path is baked in, never
  # the secret value.
  zedWithPolza = pkgs.symlinkJoin {
    name = "zed-editor-polza";
    paths = [ pkgs.zed-editor ];
    preferLocalBuild = true;
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/zeditor \
        --run 'export POLZA_API_KEY="$(${pkgs.coreutils}/bin/cat ${config.sops.secrets."polza_api_key".path} 2>/dev/null)"'
    '';
  };
in
{
  imports = [
    inputs.dms.homeModules.dank-material-shell
    inputs.dms.homeModules.niri
    inputs.dux-calendar.homeModules.dank-calendar
    inputs.dux-files.homeModules.dux-files
    inputs.dux-search.homeModules.dsearch
    inputs.niri.homeModules.niri
    inputs.zen-browser.homeModules.twilight
    inputs.sops-nix.homeManagerModules.sops
  ];

  home.username = user.name;
  home.homeDirectory = user.home;
  home.stateVersion = "26.05";

  # secrets
  sops = {
    defaultSopsFile = ./secrets.yaml;
    age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
    secrets."polza_api_key" = { };

  };

  # packages
  home.packages = with pkgs; [
    git
    nix-output-monitor
    nvd
    wl-clipboard
    cliphist
    pamixer
    wireplumber
    eza
    ripgrep
    fastfetch
    bat
    btop
    nixos-icons
    python3
    nixd
  ];

  # xdg
  xdg.configFile."kitty/kitty.conf".source = ./config/kitty/kitty.conf;
  xdg.configFile."fastfetch/config.jsonc".source = ./config/fastfetch/config.jsonc;
  xdg.configFile."btop/btop.conf".source = ./config/btop/btop.conf;
  xdg.configFile."bat/config".source = ./config/bat/config;
  xdg.configFile."micro/settings.json".source = ./config/micro/settings.json;

  # Sober's Wayland client is unusable here (niri#2682, sober#1671): text
  # boxes take no input. Force its X11 backend, which works.
  xdg.dataFile."flatpak/overrides/org.vinegarhq.Sober".text = ''
    [Context]
    sockets=!wayland;x11;
  '';

  # Shadow flatpak's exported entry (same desktop id) so every launcher path
  # goes through GameMode. gamemoderun registers from this host process; the
  # sandbox strips LD_PRELOAD, so the game itself never sees the library.
  xdg.desktopEntries."org.vinegarhq.Sober" = {
    name = "Sober";
    comment = "Play Roblox on Linux";
    exec = "${pkgs.gamemode}/bin/gamemoderun ${pkgs.flatpak}/bin/flatpak run org.vinegarhq.Sober %u";
    icon = "org.vinegarhq.Sober";
    terminal = false;
    categories = [ "Game" ];
    mimeType = [ "x-scheme-handler/roblox" "x-scheme-handler/roblox-player" ];
  };

  # gtk
  gtk.enable = true;

  # shell
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    shellAliases = {
      ls = "eza --icons --git --group-directories-first";
      ll = "eza -l --icons --git --group-directories-first";
      tree = "eza --tree --icons";
      cat = "bat --style=plain";
      grep = "rg";
      cd = "z";
      code = "zeditor";
    };
  };

  # prompt
  programs.starship = {
    enable = true;
    enableZshIntegration = true;
  };

  # cli
  programs.home-manager.enable = true;
  programs.zoxide.enable = true;
  programs.fzf.enable = true;

  # niri
  programs.niri.settings = {
    layout = {
      gaps = 10;
      center-focused-column = "on-overflow";
      always-center-single-column = true;
      default-column-width.proportion = 1.0;
      preset-column-widths = [
        { proportion = 1.0; }
        { proportion = 0.5; }
        { proportion = 0.33333; }
      ];
      border = {
        enable = true;
        width = 2;
      };
      "focus-ring".width = 2;
    };
    # DMS used to emit these into dms/layout.kdl; that include is gone, so the
    # rounded border-only tile look is owned here.
    window-rules = [
      {
        geometry-corner-radius = 16.0;
        clip-to-geometry = true;
        draw-border-with-background = false;
        tiled-state = true;
      }
    ];
    overview = {
      zoom = 0.5;
      backdrop-color = "#1e1e2e";
    };
    prefer-no-csd = true;
    hotkey-overlay.skip-at-startup = true;
    input = {
      keyboard.xkb = {
        layout = "us,ru";
        options = "grp:alt_shift_toggle";
      };
      focus-follows-mouse = {
        enable = true;
        max-scroll-amount = "0%";
      };
      warp-mouse-to-focus.enable = true;
    };
  };
  # no spawn-at-startup: systemd owns DMS.

  # dms
  # settings is config: plain JSON in the repo, linked read-only from the store,
  # so the GUI can read it but never persist an edit. session is runtime state
  # (wallpaper, lock-screen positions, launcher history) and is deliberately NOT
  # declared here: a `session` option would link it read-only again and kill hot
  # swapping. ./config/dms/session.seed.json is only the first-boot seed.
  programs.dank-material-shell = {
    enable = true;
    systemd.enable = true;
    settings = builtins.fromJSON (builtins.readFile ./config/dms/settings.json);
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
  # config/dms/settings.json. DMS ships its Mod+Comma bind in the runtime
  # generated binds.kdl, which nothing declarative owns, so drop that block here.
  home.activation.dmsDropSettingsBind = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    dmsBinds="$HOME/.config/niri/dms/binds.kdl"
    if [ -f "$dmsBinds" ] && grep -q 'Mod+Comma hotkey-overlay-title="Settings"' "$dmsBinds"; then
      run ${pkgs.gnused}/bin/sed -i '/Mod+Comma hotkey-overlay-title="Settings" {/,/^    }$/d' "$dmsBinds"
    fi
  '';

  # dux apps suite (files, calendar, search)
  programs.dank-calendar = {
    enable = true;
    systemd.enable = true;
  };

  programs.dsearch.enable = true;

  # dux files
  programs.dux-files = {
    enable = true;
    systemd.enable = true;
  };
  xdg.mimeApps.defaultApplications."inode/directory" = "dev.duxlabs.files.desktop";

  # zed
  programs.zed-editor = {
    enable = true;
    package = zedWithPolza;
    # Declarative, read-only settings.json (no runtime jq merge).
    mutableUserSettings = false;
    extensions = [ "nix" "toml" "elixir" "make" ];
    userSettings = {
      # theme comes from DMS/Matugen (dank-zed-theme.json)
      theme = {
        mode = "dark";
        dark = "DankShell Dark";
        light = "DankShell Light";
      };
      buffer_font_family = "Fira Code";

      lsp.nil.binary.path = "${pkgs.nixd}/bin/nixd";

      # No api_key here: Zed ignores it in settings.json. The wrapped package
      # exports POLZA_API_KEY (derived from provider id "polza") instead.
      language_models.openai_compatible.polza = {
        api_url = "https://polza.ai/api/v1";
        available_models = [
          {
            name = "deepseek/deepseek-v4.1-flash";
            display_name = "DeepSeek V4.1 Flash";
            max_tokens = 128000;
          }
        ];
      };

      agent.default_model = {
        provider = "polza";
        model = "deepseek/deepseek-v4.1-flash";
      };

      # mcp
      context_servers = {
        fetch.command = "${pkgs.mcp-server-fetch}/bin/mcp-server-fetch";
        filesystem = {
          command = "${pkgs.mcp-server-filesystem}/bin/mcp-server-filesystem";
          args = [ config.home.homeDirectory ];
        };
        git.command = "${pkgs.mcp-server-git}/bin/mcp-server-git";
        web-search = {
          command = "${pkgs.uv}/bin/uvx";
          args = [ "duckduckgo-mcp-server" ];
        };
      };
    };
  };

  # Replace the leftover symlink from the old sops-template generation.
  xdg.configFile."zed/settings.json".force = true;

  # zen
  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;
    profiles.default.isDefault = true;
  };

  # zen css (DMS/Matugen writes ~/.config/dms/zen.css)
  home.file."${zenProfile}/chrome/userChrome.css".source = ./config/zen/userChrome.css;
  home.file."${zenProfile}/user.js".text = ''
    user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
  '';
}
