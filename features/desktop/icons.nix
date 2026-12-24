{ den, ... }:
let
  themeName = "yet-another-monochrome-icon-set";

  # Map desktop icon names to existing icons in the theme.
  # Each key becomes apps/scalable/<key>.svg, symlinked to the existing icon.
  iconOverrides = {
    applications-system-symbolic = "applications-system";
    "com.ayugram.desktop" = "org.telegram.desktop";
    document-new = "office-document";
    "io.github.elyprismlauncher.ElyPrismLauncher" = "org.prismlauncher.PrismLauncher";
    "org.quickshell" = "plasmashell";
  };

  mkIcons =
    pkgs:
    let
      lib = pkgs.lib;
    in
    pkgs.stdenvNoCC.mkDerivation {
      pname = themeName;
      version = "1.4.2";

      src = pkgs.fetchFromGitHub {
        owner = "gettbitgirl";
        repo = "Yet-Another-Monochrome-Icon-Set";
        rev = "78561e9088b9884e471f87ac08c82045e30207f5";
        hash = "sha256-AxMm55hGa+p9TahweDy6aDgqk0jUpYn3eC6CkQ1OVMs=";
      };

      nativeBuildInputs = [ pkgs.gtk3 ];
      dontBuild = true;

      installPhase = ''
        runHook preInstall

        themeDir="$out/share/icons/${themeName}"
        mkdir -p "$themeDir"
        cp -a actions apps categories devices emblems index.theme mimetypes places preferences status "$themeDir/"

        ${lib.concatStringsSep "\n" (
          lib.mapAttrsToList (desktopIcon: themeIcon: ''
            target="$(find "$themeDir" -name ${lib.escapeShellArg "${themeIcon}.svg"} -print -quit)"
            ln -s "$(realpath --relative-to="$themeDir/apps/scalable" "$target")" \
              "$themeDir/apps/scalable/${desktopIcon}.svg"
          '') iconOverrides
        )}

        runHook postInstall
      '';

      meta = {
        description = "Yet Another Monochrome Icon Set For KDE Plasma";
        license = lib.licenses.gpl3Only;
        platforms = lib.platforms.all;
      };
    };
in
{
  den.aspects.desktop.icons = {
    includes = [ den.aspects.desktop.stylix ];

    nixos =
      { pkgs, ... }:
      {
        stylix.icons = {
          enable = true;
          package = mkIcons pkgs;
          light = themeName;
          dark = themeName;
        };
      };

    homeManager =
      { pkgs, lib, ... }:
      {
        # Override Nihil's Colloid icon theme default.
        gtk.iconTheme = {
          name = lib.mkForce themeName;
          package = lib.mkForce (mkIcons pkgs);
        };
      };
  };
}
