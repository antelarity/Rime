# Nihil: vendored upstream (modules/desktop/nihil/_upstream, MIT, upstream
# commit adcea0a7559f06ef1cb58ecf2654f19c170c2e96). The leading underscore
# keeps upstream's .nix files out of import-tree.
#
# Upstream assembles its shell at build time: home/shell plus generated
# Tokens.qml, Config.qml and Lang.qml plus compiled glass shaders. This aspect
# reproduces that build from the vendored tree with Nihil's own theme
# (theme/nihil.nix), so 2b can bridge rime.theme into it later.
{ ... }:
let
  upstream = ./_upstream;
  theme = import "${upstream}/theme/nihil.nix";
  i18n = import "${upstream}/theme/i18n.nix";
  language = "en";
in
{
  den.aspects.nihil = {
    nixos =
      { pkgs, ... }:
      {
        programs.hyprland.enable = true;
        environment.systemPackages = [
          pkgs.hyprland
          pkgs.quickshell
        ];
      };

    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        inherit (config) xdg;

        # The shell's own pragma names the icon theme; fall back when GTK has
        # none, so the generated file is always valid QML.
        iconTheme =
          if config.gtk.iconTheme == null || config.gtk.iconTheme.name == null then
            "Adwaita"
          else
            config.gtk.iconTheme.name;

        qml = import "${upstream}/theme/qml.nix" {
          inherit pkgs lib;
          nihil = theme // {
            tokens = theme;
            inherit language;
            strings = i18n.${language};
          };
        };

        shaders = import "${upstream}/theme/shaders.nix" { inherit pkgs; };

        cavaConfig = pkgs.writeText "nihil-cava.conf" ''
          [general]
          bars = 24
          framerate = 30
          autosens = 1

          [input]
          method = pipewire
          source = auto

          [output]
          method = raw
          raw_target = /dev/stdout
          data_format = ascii
          ascii_max_range = 6
          bar_delimiter = 59
          frame_delimiter = 10

          [smoothing]
          noise_reduction = 70
        '';

        # 2a boots on Nihil's own dot-matrix renders; they are not built yet, so
        # the backdrop stays flat black until 2b/2c adds them.
        wallpaperDir = pkgs.runCommand "nihil-wallpapers" { } "mkdir -p $out";

        settingsJson = pkgs.writeText "nihil-settings.json" (
          builtins.toJSON {
            version = 1;
            user = {
              name = config.home.username;
              fullName = "";
            };
            host.name = "rime";
            language = "en";
            locale = "en_US.UTF-8";
            timeZone = "UTC";
            keyboard = {
              layout = "us";
              variant = "";
              model = "";
            };
            outputs = { };
            primaryOutput = "";
            wallpaper = "night";
            nilo = {
              enable = false;
              acceleration = "cpu";
              integratedGpu = false;
            };
            binds = { };
            gestures = { };
            programs = [ ];
            fingerprint = false;
            ssh = false;
          }
        );

        widgets = [
          "clock"
          "calendar"
          "network"
          "system"
          "media"
          "weather"
          "photo"
          "note"
          "github"
        ];
        widgetDefaults = [
          "clock"
          "media"
        ];
        trayHidden = [
          "nm-applet"
          "blueman"
        ];

        sounds = {
          menu = "${upstream}/sounds/nihil/menu.ogg";
          notify = "${upstream}/sounds/nihil/notify.ogg";
          critical = "${upstream}/sounds/nihil/critical.ogg";
          charge = "${upstream}/sounds/nihil/charge.ogg";
        };

        # Only the commands reachable before 2b installs Nihil's helper
        # scripts point at real binaries; the rest are no-ops until then.
        cmd = {
          sh = "${pkgs.bash}/bin/sh";
          ffmpeg = "true";
          curl = "${pkgs.curl}/bin/curl";
          df = "${pkgs.coreutils}/bin/df";
          calendar = "true";
          nmcli = "${pkgs.networkmanager}/bin/nmcli";
          nmEditor = "true";
          notifySend = "${pkgs.libnotify}/bin/notify-send";
          brightnessctl = "true";
          pwPlay = "${pkgs.pipewire}/bin/pw-play";
          rfkill = "${pkgs.util-linux}/bin/rfkill";
          hyprsunset = "true";
          ip = "${pkgs.iproute2}/bin/ip";
          cava = "true";
          qalc = "true";
          wlCopy = "${pkgs.wl-clipboard}/bin/wl-copy";
          systemctl = "${pkgs.systemd}/bin/systemctl";
          uwsm = "true";
          xdgOpen = "${pkgs.xdg-utils}/bin/xdg-open";
          pavucontrol = "true";
          blueman = "true";
          terminal = "${pkgs.kitty}/bin/kitty";
          watch = "true";
          editor = "true";
          lock = "true";
          powerOff = "true";
          micLedSync = "true";
          wallpaper = "true";
          clipboard = "true";
          record = "true";
          shot = "true";
          xdgUserDir = "${pkgs.xdg-user-dirs}/bin/xdg-user-dir";
          hyprctl = "${pkgs.hyprland}/bin/hyprctl";
          sudo = "/run/wrappers/bin/sudo";
          nihil = "true";
          timedatectl = "${pkgs.systemd}/bin/timedatectl";
        };

        bindDefaults = {
          keys = { };
          gestures = { };
        };
        gestures = {
          workspaces = 3;
          close = 3;
          launcher = 3;
          maximize = 3;
          special = 3;
        };

        configQml = pkgs.writeText "Config.qml" ''
          pragma Singleton

          import Quickshell

          // Generated by modules/desktop/nihil/default.nix from the vendored
          // upstream tree, with Nihil's own tokens and conservative defaults.
          Singleton {
              readonly property var barOutputs: ${builtins.toJSON [ ]}
              readonly property string primaryOutput: ""
              readonly property int persistentWorkspaces: 3
              readonly property var widgets: ${builtins.toJSON widgets}
              readonly property var widgetDefaults: ${builtins.toJSON widgetDefaults}
              readonly property var trayHidden: ${builtins.toJSON trayHidden}
              readonly property var wallpapers: ${builtins.toJSON [ ]}
              readonly property int clipboard: 8
              readonly property string cavaConfig: ${builtins.toJSON "${cavaConfig}"}
              readonly property string xkbLayouts: "{}"
              readonly property var sounds: ${builtins.toJSON sounds}
              readonly property var cmd: ${builtins.toJSON cmd}
              readonly property var nilo: ${builtins.toJSON {
                enabled = false;
                agent = "";
              }}
              readonly property var deck: ${builtins.toJSON {
                enabled = false;
                command = "";
                port = 0;
              }}
              readonly property string settingsFile: ${builtins.toJSON "${xdg.configHome}/nihil/settings.json"}
              readonly property string wallpaperDir: ${builtins.toJSON "${wallpaperDir}"}
              readonly property string user: ${builtins.toJSON config.home.username}
              readonly property string greeting: "ex nihilo"
              readonly property var binds: ${builtins.toJSON { }}
              readonly property var bindDefaults: ${builtins.toJSON bindDefaults}
              readonly property var gestures: ${builtins.toJSON gestures}
              readonly property var programs: ${builtins.toJSON [ ]}
          }
        '';

        shell = pkgs.runCommand "nihil-shell" { } ''
          cp -r ${upstream + "/home/shell"} $out
          chmod -R u+w $out
          cp ${shaders}/*.qsb $out/shaders/
          mkdir -p $out/config
          cp ${qml.tokens} $out/theme/Tokens.qml
          cp ${qml.lang} $out/config/Lang.qml
          cp ${configQml} $out/config/Config.qml
          substituteInPlace $out/shell.qml --replace-fail "@ICON_THEME@" "${iconTheme}"
        '';
      in
      {
        # Hyprland's own HM module starts hyprland-session.target (which links
        # graphical-session.target), so the Nihil unit below is pulled in.
        # The NixOS module owns the package, so HM must not install another.
        wayland.windowManager.hyprland = {
          enable = true;
          configType = "lua";
          package = null;
          portalPackage = null;
          systemd.enable = true;
          settings = {
            monitor = [ ", preferred, auto, auto" ];
            input.kb_layout = "us";
            # Escape hatches if Nihil fails to paint the session. In Lua mode
            # an `_args` attrset renders as hl.bind(keys, dispatcher).
            bind = [
              { _args = [ "SUPER + Return" (lib.generators.mkLuaInline ''hl.dsp.exec_cmd("kitty")'') ]; }
              { _args = [ "SUPER + Q" (lib.generators.mkLuaInline "hl.dsp.window.close()") ]; }
              { _args = [ "SUPER + SHIFT + E" (lib.generators.mkLuaInline "hl.dsp.exit()") ]; }
              { _args = [ "SUPER + M" (lib.generators.mkLuaInline "hl.dsp.exit()") ]; }
              { _args = [ "SUPER + Tab" (lib.generators.mkLuaInline "hl.dsp.window.cycle_next()") ]; }
              { _args = [ "SUPER + H" (lib.generators.mkLuaInline ''hl.dsp.focus({ direction = "left" })'') ]; }
              { _args = [ "SUPER + L" (lib.generators.mkLuaInline ''hl.dsp.focus({ direction = "right" })'') ]; }
              { _args = [ "SUPER + J" (lib.generators.mkLuaInline ''hl.dsp.focus({ direction = "down" })'') ]; }
              { _args = [ "SUPER + K" (lib.generators.mkLuaInline ''hl.dsp.focus({ direction = "up" })'') ]; }
            ];
          };
          # Belt-and-suspenders: the unit is WantedBy/After
          # graphical-session.target, but start it explicitly in case the
          # target isn't reached. `systemctl start` is idempotent. There is no
          # Lua `exec-once`; HM appends `extraConfig` verbatim.
          extraConfig = ''
            hl.on("hyprland.start", function()
              hl.exec_cmd("systemctl --user start nihil")
            end)
          '';
        };

        xdg.configFile."quickshell/nihil".source = shell;
        xdg.configFile."nihil/settings.json".source = settingsJson;

        home.packages = [ pkgs.quickshell ];

        systemd.user.services.nihil = {
          Unit = {
            Description = "NIHIL shell (Quickshell)";
            After = [ "graphical-session.target" ];
            PartOf = [ "graphical-session.target" ];
            X-Restart-Triggers = [ "${shell}" ];
          };
          Service = {
            ExecStart = "${pkgs.quickshell}/bin/qs -c nihil";
            Restart = "on-failure";
            RestartSec = "2s";
            KillMode = "process";
            Environment = [
              "QT_QPA_PLATFORM=wayland;xcb"
              "QT_QPA_PLATFORMTHEME=qt6ct"
              "_JAVA_AWT_WM_NONREPARENTING=1"
            ];
          };
          Install.WantedBy = [ "graphical-session.target" ];
        };
      };
  };

  flake-file.inputs.stylix = {
    url = "github:nix-community/stylix/release-26.05";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
