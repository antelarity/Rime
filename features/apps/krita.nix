{ den, ... }:
{
  den.aspects.apps.krita = {
    includes = [ den.aspects.desktop.stylix ];

    nixos = {
      # OpenTabletDriver supports the XENX P3-1060 and gives the express keys and
      # pen buttons usable bindings over uinput on Wayland.
      hardware.opentabletdriver.enable = true;
    };

    homeManager =
      {
        config,
        host,
        lib,
        pkgs,
        ...
      }:
      let
        # Match the Stylix-generated KDE color scheme on every Krita launch,
        # including when an already running instance later overwrites kritarc.
        kritaTheme = "NIHIL";
        ensureKritaTheme = pkgs.writeShellScript "ensure-krita-theme" ''
          set -eu
          config="''${1:-''${XDG_CONFIG_HOME:-$HOME/.config}/kritarc}"
          [ -e "$config" ] || exit 0
          ${pkgs.perl}/bin/perl -e '
            use strict;
            use warnings;
            my ($file, $theme) = @ARGV;
            open my $fh, "<", $file or die "Cannot read $file: $!";
            my @lines = <$fh>;
            close $fh;
            my $inTheme = 0;
            my $hasThemeSection = 0;
            my $updated = 0;
            for my $line (@lines) {
              if ($line =~ /^\s*\[([^\]]*)\]\s*$/) {
                $inTheme = ($1 eq "theme");
                $hasThemeSection = 1 if $inTheme;
              }
              if ($inTheme && $line =~ /^\s*Theme\s*=/) {
                $line = "Theme=$theme\n";
                $updated = 1;
              }
            }
            if (!$updated) {
              if ($hasThemeSection) {
                my @out;
                my $inserted = 0;
                $inTheme = 0;
                for my $line (@lines) {
                  push @out, $line;
                  if ($line =~ /^\s*\[([^\]]*)\]\s*$/) {
                    $inTheme = ($1 eq "theme");
                    if ($inTheme && !$inserted) {
                      push @out, "Theme=$theme\n";
                      $inserted = 1;
                      $updated = 1;
                    }
                  }
                }
                @lines = @out if $inserted;
              }
              if (!$updated) {
                push @lines, "\n" unless !@lines || $lines[-1] =~ /\n\z/;
                push @lines, "[theme]\nTheme=$theme\n";
              }
            }
            open my $out, ">", $file or die "Cannot write $file: $!";
            print {$out} @lines;
            close $out;
          ' "$config" ${kritaTheme}
        '';

        # nixpkgs wraps krita with the large G'MIC binary plugin by default
        kritaBase = pkgs.krita.override { binaryPlugins = [ ]; };
        krita = pkgs.symlinkJoin {
          name = "krita-${kritaBase.version}";
          paths = [ kritaBase ];
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postBuild = ''
            rm "$out/bin/krita"
            makeWrapper ${kritaBase}/bin/krita "$out/bin/krita" \
              --set NOSPLASH 1 \
              --run ${ensureKritaTheme}
          '';
          inherit (kritaBase) version meta passthru;
        };

        primaryOutput = host.nihil.primaryOutput or (builtins.head (builtins.attrNames host.nihil.outputs));
        output = host.nihil.outputs.${primaryOutput};
        outputScale = output.scale or 1;
        displayWidth = output.width / outputScale;
        displayHeight = output.height / outputScale;

        # XENX P3-1060 active area from OpenTabletDriver's configuration
        tabletWidth = 254;
        tabletHeight = 158.75;
        displayRatio = displayWidth / displayHeight;
        tabletRatio = tabletWidth / tabletHeight;
        areaWidth = if displayRatio > tabletRatio then tabletWidth else tabletHeight * displayRatio;
        areaHeight = if displayRatio > tabletRatio then tabletWidth / displayRatio else tabletHeight;

        adaptiveBinding = binding: {
          Path = "OpenTabletDriver.Desktop.Binding.AdaptiveBinding";
          Settings = [
            {
              Property = "Binding";
              Value = binding;
            }
          ];
          Enable = true;
        };

        keyBinding = key: {
          Path = "OpenTabletDriver.Desktop.Binding.KeyBinding";
          Settings = [
            {
              Property = "Key";
              Value = key;
            }
          ];
          Enable = true;
        };

        multiKeyBinding = keys: {
          Path = "OpenTabletDriver.Desktop.Binding.MultiKeyBinding";
          Settings = [
            {
              Property = "Keys";
              Value = keys;
            }
          ];
          Enable = true;
        };

        otdSettings = pkgs.writeText "OpenTabletDriver-settings.json" (
          builtins.toJSON {
            Revision = pkgs.opentabletdriver.version;
            Profiles = [
              {
                Tablet = "XENX P3-1060";
                OutputMode = {
                  Path = "OpenTabletDriver.Desktop.Output.LinuxArtistMode";
                  Settings = [ ];
                  Enable = true;
                };
                Filters = [ ];
                AbsoluteModeSettings = {
                  Display = {
                    Width = displayWidth;
                    Height = displayHeight;
                    X = displayWidth / 2;
                    Y = displayHeight / 2;
                    Rotation = 0;
                  };
                  Tablet = {
                    Width = areaWidth;
                    Height = areaHeight;
                    X = tabletWidth / 2;
                    Y = tabletHeight / 2;
                    Rotation = 0;
                  };
                  EnableClipping = true;
                  EnableAreaLimiting = false;
                  LockAspectRatio = false;
                };
                RelativeModeSettings = {
                  XSensitivity = 10;
                  YSensitivity = 10;
                  RelativeRotation = 0;
                  RelativeResetDelay = "00:00:00.1000000";
                };
                Bindings = {
                  TipActivationThreshold = 1;
                  TipButton = adaptiveBinding "Tip";
                  EraserActivationThreshold = 1;
                  EraserButton = adaptiveBinding "Eraser";
                  PenButtons = [
                    (adaptiveBinding "Button 1")
                    (adaptiveBinding "Button 2")
                  ];
                  AuxButtons = [
                    (multiKeyBinding "Control+Z")
                    (multiKeyBinding "Control+Shift+Z")
                    (keyBinding "B")
                    (keyBinding "E")
                    (keyBinding "LeftBracket")
                    (keyBinding "RightBracket")
                    (keyBinding "M")
                    (keyBinding "Tab")
                    (multiKeyBinding "Control+S")
                    (keyBinding "X")
                  ];
                  MouseButtons = [ ];
                  MouseScrollUp = null;
                  MouseScrollDown = null;
                  WheelBindings = [ ];
                  DisablePressure = false;
                  DisableTilt = false;
                  DisableRotation = false;
                  EnableDragBindings = false;
                };
              }
            ];
            LockUsableAreaDisplay = true;
            LockUsableAreaTablet = true;
            Tools = [ ];
          }
        );

        kritarc = pkgs.writeText "kritarc" ''
          [General]
          firstRun=false
          FetchNews=false
          hideDevFundBanner=true
          AutoSaveInterval=300
          touchPainting=2
          sessionOnStartup=0
          useRightMiddleTabletButtonWorkaround=false
          useIgnoreHistoricTabletEventsWorkaround=false
          hideTouchAndStylusCursorsWorkaround=false
          showOnCanvasMessages=true

          [theme]
          Theme=${kritaTheme}

          [SplashScreen]
          HideSplashAfterStartup=true
        '';
      in
      {
        home.packages = [ krita ];

        home.activation.kritaTabletConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          run mkdir -p "${config.xdg.configHome}"

          if [ ! -e "${config.xdg.configHome}/kritarc" ]; then
            run install -m 0644 ${kritarc} "${config.xdg.configHome}/kritarc"
          fi
          run ${ensureKritaTheme} "${config.xdg.configHome}/kritarc"

          run mkdir -p "${config.xdg.configHome}/OpenTabletDriver"
          run install -m 0644 ${otdSettings} "${config.xdg.configHome}/OpenTabletDriver/settings.json"
        '';
      };
  };
}
