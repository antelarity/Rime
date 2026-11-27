{ inputs, ... }:
{
  den.aspects.dms.homeManager = { pkgs, ... }: {
    imports = [
      inputs.dms.homeModules.dank-material-shell
      inputs.dms.homeModules.niri
    ];

    # settings is config: plain data declared here, rendered to JSON by the HM
    # module and linked read-only from the store, so the GUI can read it but
    # never persist an edit. session is runtime state (wallpaper folder,
    # lock-screen positions, launcher history) owned by DMS alone: nothing here
    # seeds it, pins keys in it, or rewrites files DMS generates, so the
    # config/state split stays clean.
    programs.dank-material-shell = {
      enable = true;
      systemd.enable = true;
      settings = {
        lockAtStartup = true;
        dmsWindowsFloatingSeeded = [ "niri" ];
        configVersion = 42;
        lockScreenPowerOffMonitorsOnLock = false;
        lockScreenWallpaperFillMode = "Fill";
        lockScreenWidgetInstances = [
          {
            id = "lock_clock";
            widgetType = "desktopClock";
            enabled = true;
            config = {
              displayPreferences = [ "all" ];
              syncPositionAcrossScreens = true;
              style = "expressive";
              transparency = 0;
              weight = 0;
              twoTone = true;
              showDate = false;
              showDigitalSeconds = false;
              showAnalogNumbers = false;
              showAnalogSeconds = true;
              autoPosition = true;
              colorMode = "default";
              customColor = "#ffffff";
            };
          }
          {
            id = "lock_date";
            widgetType = "lockDate";
            enabled = false;
            config = {
              displayPreferences = [ "all" ];
              syncPositionAcrossScreens = true;
              format = "short";
              colorMode = "default";
              customColor = "#ffffff";
            };
          }
          {
            id = "lock_auth";
            widgetType = "lockAuth";
            enabled = true;
            config = {
              displayPreferences = [ "all" ];
              syncPositionAcrossScreens = true;
              style = "expressive";
              profileVisibility = "always";
              passwordVisibility = "always";
            };
          }
          {
            id = "lock_notifications";
            widgetType = "lockNotifications";
            enabled = true;
            config = {
              displayPreferences = [ "all" ];
              syncPositionAcrossScreens = true;
              mode = 2;
            };
          }
          {
            id = "lock_status";
            widgetType = "lockStatus";
            enabled = true;
            config = {
              displayPreferences = [ "all" ];
              syncPositionAcrossScreens = true;
              showMediaPlayer = true;
              showWeather = true;
              background = false;
            };
          }
          {
            id = "lock_power";
            widgetType = "lockPower";
            enabled = false;
            config = {
              displayPreferences = [ "all" ];
              syncPositionAcrossScreens = true;
              shape = "round";
            };
          }
        ];
        greeterWidgetInstances = [
          {
            id = "lock_clock";
            widgetType = "desktopClock";
            enabled = true;
            config = {
              displayPreferences = [ "all" ];
              syncPositionAcrossScreens = true;
              style = "expressive";
              transparency = 0;
              weight = 0;
              twoTone = true;
              showDate = false;
              showDigitalSeconds = false;
              showAnalogNumbers = false;
              showAnalogSeconds = true;
              autoPosition = true;
              colorMode = "default";
              customColor = "#ffffff";
            };
          }
          {
            id = "lock_date";
            widgetType = "lockDate";
            enabled = false;
            config = {
              displayPreferences = [ "all" ];
              syncPositionAcrossScreens = true;
              format = "short";
              colorMode = "default";
              customColor = "#ffffff";
            };
          }
          {
            id = "lock_auth";
            widgetType = "lockAuth";
            enabled = true;
            config = {
              displayPreferences = [ "all" ];
              syncPositionAcrossScreens = true;
              style = "expressive";
              profileVisibility = "always";
              passwordVisibility = "always";
            };
          }
          {
            id = "lock_status";
            widgetType = "lockStatus";
            enabled = true;
            config = {
              displayPreferences = [ "all" ];
              syncPositionAcrossScreens = true;
              showMediaPlayer = true;
              showWeather = true;
              background = false;
            };
          }
          {
            id = "lock_power";
            widgetType = "lockPower";
            enabled = false;
            config = {
              displayPreferences = [ "all" ];
              syncPositionAcrossScreens = true;
              shape = "round";
            };
          }
          {
            id = "greeter_session";
            widgetType = "greeterSession";
            enabled = true;
            config = {
              displayPreferences = [ "all" ];
              syncPositionAcrossScreens = true;
            };
          }
        ];
        lockPamExternallyManaged = false;
        dashOptions = { };
        weatherProviders = [
          {
            id = "openmeteo";
            enabled = false;
          }
          {
            id = "metno";
            enabled = true;
          }
        ];
        textRenderQuality = 3;
        animationDuration = 750;
        popoutAnimationDuration = 500;
        modalAnimationDuration = 500;
        notificationAnimationDuration = 600;
        syncComponentAnimationSpeeds = false;
        springBounce = 0;
        motionEffect = 3;
        enableRippleEffects = true;
        reduceMotion = false;
        # Explicit, so the shell never falls back to probing settings.ini or
        # GSettings: matugen repoints the Tela-Matugen link, the name stays put.
        iconThemeDark = "Tela-Matugen";
        iconThemeLight = "Tela-Matugen";
        iconThemePerMode = false;
        cursorSettings = {
          theme = "System Default";
          size = 24;
          niri = {
            hideWhenTyping = false;
            hideAfterInactiveMs = 0;
          };
        };
        connectedFrameBarStyleBackups = { };
        frameEnabled = false;
        barConfigs = [
          {
            id = "default";
            name = "Main Bar";
            enabled = true;
            position = 0;
            screenPreferences = [ "all" ];
            showOnLastDisplay = true;
            leftWidgets = [
              "launcherButton"
              "workspaceSwitcher"
              {
                id = "focusedWindow";
                enabled = true;
              }
            ];
            centerWidgets = [
              {
                id = "music";
                enabled = true;
              }
              {
                id = "clock";
                enabled = true;
              }
              "weather"
            ];
            rightWidgets = [
              {
                id = "systemTray";
                overflowMode = "always";
                trayAutoOverflow = true;
                trayIconSpacing = 0;
              }
              "cpuUsage"
              "memUsage"
              {
                id = "notificationButton";
                enabled = true;
              }
              "controlCenterButton"
            ];
            spacing = 4;
            innerPadding = 2;
            barInsetPadding = -1;
            barLengthPadding = 0;
            barLengthMode = "percent";
            barLengthPercent = 80;
            bottomGap = 0;
            attachToScreenEdge = false;
            followInterfaceStyle = true;
            transparency = 1;
            surfaceColor = "default";
            surfaceCustomColor = "#6750A4";
            widgetFollowInterfaceStyle = true;
            widgetTransparency = 1;
            squareCorners = false;
            noBackground = true;
            widgetStyle = "segments";
            maximizeWidgetIcons = false;
            maximizeWidgetText = false;
            widgetPadding = 8;
            batteryColorMode = "theme";
            gothCornersEnabled = false;
            gothCornerRadiusOverride = false;
            gothCornerRadiusValue = 12;
            borderEnabled = false;
            borderColor = "surfaceText";
            borderOpacity = 1;
            borderThickness = 1;
            widgetOutlineEnabled = false;
            widgetOutlineColor = "primary";
            widgetOutlineOpacity = 1;
            widgetOutlineThickness = 1;
            fontScale = 1;
            iconScale = 1;
            autoHide = false;
            autoHideStrict = false;
            autoHideDelay = 250;
            showOnWindowsOpen = false;
            openOnOverview = false;
            visible = true;
            popupGapsAuto = true;
            popupGapsManual = 4;
            maximizeDetection = true;
            useOverlayLayer = false;
            hideOnFullscreen = false;
            scrollEnabled = true;
            scrollXBehavior = "focusWindow";
            scrollYBehavior = "workspace";
            middleClickAction = "none";
            rightClickAction = "none";
            clickActionFollowMouse = false;
            shadowIntensity = 0;
            shadowOpacity = 60;
            shadowColorMode = "default";
            shadowCustomColor = "#000000";
            shadowDirectionMode = "inherit";
            shadowDirection = "top";
            clickThrough = false;
            hoverPopouts = false;
            hoverPopoutDelay = 150;
            dot = false;
            islandFloating = false;
            islandPlacement = "free";
            islandNotch = true;
            islandAlongOffset = 0;
            islandReserveThickness = 40;
            islandRouteLauncher = "follow";
            islandInteractionMode = "hybrid";
            island = false;
          }
        ];
        widgetColorMode = "default";
        currentThemeCategory = "dynamic";
        currentThemeName = "dynamic";
        controlCenterWidgets = [
          {
            id = "user";
            enabled = true;
            w = 5;
            h = 1;
          }
          {
            id = "settings";
            enabled = true;
            w = 1;
            h = 1;
            small = true;
          }
          {
            id = "lock";
            enabled = true;
            w = 1;
            h = 1;
            small = true;
          }
          {
            id = "power";
            enabled = true;
            w = 1;
            h = 1;
            small = true;
          }
          {
            id = "brightnessSlider";
            enabled = true;
            w = 4;
            h = 1;
            small = true;
          }
          {
            id = "volumeSlider";
            enabled = true;
            w = 4;
            h = 1;
            small = true;
          }
          {
            id = "wifi";
            enabled = true;
            w = 4;
            h = 1;
          }
          {
            id = "bluetooth";
            enabled = true;
            w = 4;
            h = 1;
          }
          {
            id = "audioOutput";
            enabled = true;
            w = 4;
            h = 1;
          }
          {
            id = "audioInput";
            enabled = true;
            w = 4;
            h = 1;
          }
          {
            id = "darkMode";
            enabled = true;
            w = 2;
            h = 1;
          }
          {
            id = "nightMode";
            enabled = true;
            w = 2;
            h = 1;
          }
          {
            id = "doNotDisturb";
            enabled = true;
            w = 2;
            h = 1;
          }
          {
            id = "idleInhibitor";
            enabled = true;
            w = 2;
            h = 1;
          }
          {
            id = "battery";
            enabled = true;
            w = 4;
            h = 1;
          }
          {
            id = "diskUsage";
            enabled = true;
            w = 4;
            h = 1;
          }
          {
            id = "runningApps";
            enabled = true;
            w = 7;
            h = 1;
            small = true;
          }
          {
            id = "edit";
            enabled = true;
            w = 1;
            h = 1;
            small = true;
          }
        ];
        calendarBackend = "dankcal";
        showSeconds = false;
        clockFormat = "auto";
        showWeekNumber = false;
        dockConfigs = [
          {
            id = "dock";
            name = "Dock";
            enabled = false;
            screenPreferences = [ "all" ];
            showOnLastDisplay = true;
            position = 1;
            mode = "compact";
            middleClickAction = "close";
            taskbarAlign = "center";
            widgetExpansion = "popout";
            iconSize = 42;
            spacing = 8;
            itemSpacing = 8;
            margin = 8;
            bottomGap = 0;
            transparency = 1;
            followInterfaceStyle = true;
            autoHide = false;
            smartAutoHide = false;
            useOverlayLayer = false;
            editOnRightClick = false;
            showOnFullscreen = false;
            openOnOverview = false;
            groupByApp = false;
            separatePinnedAndRunningApps = false;
            restoreSpecialWorkspaceOnClick = false;
            isolateDisplays = false;
            indicatorStyle = "circle";
            borderEnabled = false;
            borderColor = "surfaceText";
            borderOpacity = 1;
            borderThickness = 1;
            launcherEnabled = true;
            launcherLogoMode = "os";
            launcherLogoCustomPath = "";
            launcherLogoColorOverride = "";
            launcherLogoSizeOffset = 0;
            launcherLogoBrightness = 0.5;
            launcherLogoContrast = 1;
            maxVisibleApps = 0;
            maxVisibleRunningApps = 0;
            showOverflowBadge = true;
            showTrash = false;
            trashFileManager = "default";
            trashCustomCommand = "";
            magnification = false;
            magnificationScale = 130;
            magnificationProfile = "parabolic";
            magnificationExpand = false;
            order = [ ];
            widgets = [
              {
                id = "dock_launcher";
                widgetId = "dockLauncher";
                enabled = true;
              }
              {
                id = "dock_apps";
                widgetId = "appsDock";
                enabled = true;
              }
              {
                id = "dock_trash";
                widgetId = "dockTrash";
                enabled = true;
              }
            ];
          }
        ];
        builtInPluginSettings = {
          dms_qr_generator = {
            trigger = "qrg";
          };
          dms_power = {
            trigger = "pw";
          };
          dms_clipboard_search = {
            trigger = "cb";
          };
          dms_settings_search = {
            trigger = "?";
          };
        };
        launcherStyle = "spotlight";
        dankLauncherV2ShowFooter = false;
        modalDarkenBackground = true;
        launcherEnterAction = "launch";
        niriLayoutGapsOverride = -2;
        niriLayoutBorderSize = -1;
        scrollbarsEnabled = false;
      };
      niri.includes = {
        enable = true;
        override = true;
        originalFileName = "hm";
        # No "layout": gaps, border and focus-ring are owned by
        # programs.niri.settings.
        #
        # No "cursor" either: dms/cursor.kdl would pin the theme DMS resolved at
        # startup over the one Matugen matches to the wallpaper.
        filesToInclude = [
          "alttab"
          "binds-next"
          "binds"
          "colors"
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
  };

  flake-file.inputs.dms = {
    url = "github:duxlabs-dev/dux-shell/stable";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
