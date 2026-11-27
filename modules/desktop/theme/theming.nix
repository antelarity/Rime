{ ... }:
{
  den.aspects.theming.homeManager = { config, pkgs, ... }: {
    # DMS's Matugen run already writes ~/.config/gtk-{3,4}.0/dank-colors.css and
    # ~/.local/share/color-schemes/DankMatugen.colors on every wallpaper change,
    # but it only wires them in when a button in its own settings is pressed.
    # These declarations do that wiring, so GTK and Qt apps follow the wallpaper
    # by themselves.
    gtk = {
      # GTK3 takes its named colours from adw-gtk3, which backports the
      # libadwaita names the Matugen template defines. settings.ini selects it
      # because no dconf daemon runs here for gsettings writes to persist.
      theme = {
        name = "adw-gtk3";
        package = pkgs.adw-gtk3;
      };

      # GTK4 ignores gtk-theme-name and reads the same names from user CSS.
      gtk3.extraCss = ''@import url("dank-colors.css");'';
      gtk4.extraCss = ''@import url("dank-colors.css");'';
    };

    # qt6ct is the Qt6 platform theme plugin; DMS also treats its presence as
    # the signal that Qt apps want theming at all.
    home.packages = [ pkgs.qt6Packages.qt6ct ];

    home.sessionVariables = {
      QT_QPA_PLATFORMTHEME = "qt6ct";
      # Qt finds the platform theme plugin only through the plugin path.
      # Wrappers prepend their own entries, so an app's own plugins keep
      # priority.
      QT_PLUGIN_PATH = "${pkgs.qt6Packages.qt6ct}/${pkgs.qt6.qtbase.qtPluginPrefix}";
    };

    # qt6ct has no non-interactive way to pick a scheme, so name it here. The
    # path is one of DMS's own Matugen outputs, regenerated per wallpaper.
    xdg.configFile."qt6ct/qt6ct.conf".text = ''
      [Appearance]
      custom_palette=true
      color_scheme_path=${config.xdg.dataHome}/color-schemes/DankMatugen.colors
      # Stable name the icons aspect repoints per wallpaper.
      icon_theme=Papirus-Matugen
    '';
  };
}
