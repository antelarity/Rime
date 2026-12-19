{ inputs, ... }:
{
  den.aspects.apps.gaming.cordial.homeManager =
    { pkgs, ... }:
    let
      cordial = inputs.cordial.packages.${pkgs.stdenv.hostPlatform.system}.default;
    in
    {
      # Nix wraps cordial-run and leaves its real binary at .cordial-run-wrapped.
      # Cordial's freeze recovery only signals a process whose /proc/<pid>/exe basename is cordial-run.
      home.packages = [
        (pkgs.stdenvNoCC.mkDerivation {
          pname = "cordial";
          inherit (cordial) version;

          dontUnpack = true;
          nativeBuildInputs = [ pkgs.wrapGAppsHook4 ];
          buildInputs = with pkgs; [
            gtk4
            libadwaita
            glib
            gdk-pixbuf
            cairo
            pango
            graphene
            wayland
            libxkbcommon
            gsettings-desktop-schemas
            pipewire
            webkitgtk_6_0
            alsa-lib
            libpulseaudio
            zlib
            boost
          ];

          dontWrapGApps = true;

          installPhase = ''
            mkdir -p $out/bin
            ln -s ${cordial}/share $out/share
            cp ${cordial}/bin/.cordial-run-wrapped $out/bin/cordial-run
            cp ${cordial}/bin/.cordial-shell-wrapped $out/bin/cordial-shell
            ln -s cordial-shell $out/bin/cordial
          '';

          preFixup = ''
            gappsWrapperArgs+=(
              --prefix LD_LIBRARY_PATH : "${
                pkgs.lib.makeLibraryPath (
                  with pkgs;
                  [
                    vulkan-loader
                    pipewire
                    libpulseaudio
                    alsa-lib
                  ]
                )
              }"
              --prefix PATH : "${pkgs.lib.makeBinPath [ pkgs.deno ]}"
            )
          '';

          postFixup = ''
            wrapGApp "$out/bin/cordial-shell"
          '';
        })
      ];
    };
}
