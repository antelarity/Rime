{ ... }:
{
  den.aspects.fastfetch.homeManager =
    { pkgs, config, ... }:

    let
      # Vendored pure: fastfetch's `kitty` logo type needs an image file, and the
      # webp is transcoded by imagemagick inside the kitty terminal protocol.
      # Pinned to a commit so the hash below cannot go stale under us.
      logo = pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/borko17/fastfetch-config/d796b233ee12333c307d5902d3124884f7a84080/fastfetch/logo/nixos_logo_1.webp";
        hash = "sha256-xZ9XcH7rtLaTOQABKtg0ltTXJLn+Y/P5wZZ0t34EIh0=";
      };

      # Matugen template: fastfetch parses hex colours into 24-bit SGR itself, so
      # the palette stays in the generated scheme instead of literal escape codes.
      # output/text = on_surface, separator = outline, keys/title = primary.
      matugenTemplate = pkgs.writeText "matugen-fastfetch.jsonc" (
        builtins.replaceStrings [ "@configHome@" ] [ config.xdg.configHome ] (
          builtins.readFile ./fastfetch.jsonc
        )
      );

      # Recolour the logo from the primary in colors.json: it lands synchronously,
      # whereas the generated fastfetch config is still stale while hooks run.
      recolourLogo = pkgs.writeShellApplication {
        name = "matugen-fastfetch";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.imagemagick
          pkgs.jq
        ];
        text =
          builtins.replaceStrings
            [ "@configHome@" "@paletteFile@" ]
            [ config.xdg.configHome config.theming.matugen.paletteFile ]
            (builtins.readFile ./fastfetch-recolour.sh);
      };
    in
    {
      # fastfetch's config is wallpaper-owned: Matugen renders the template below
      # into ~/.config/fastfetch/config.jsonc on every palette change, so that path
      # must not be a home-manager file. Only the package is declared.
      home.packages = [ pkgs.fastfetch ];

      # The fastfetch hook reads this as the recolour source; the generated PNG next to
      # it is Matugen-owned and therefore never a home-manager file.
      home.file.".config/fastfetch/images/nixos-logo.webp".source = logo;

      xdg.configFile."matugen/templates/fastfetch.jsonc".source = matugenTemplate;

      # Rendered after the cursor template, whose colors.json carries the primary
      # the logo is recoloured with.
      theming.matugen = {
        templates.fastfetch = {
          input = "${config.xdg.configHome}/matugen/templates/fastfetch.jsonc";
          output = "${config.xdg.configHome}/fastfetch/config.jsonc";
        };
        hooks = [
          {
            order = 30;
            package = recolourLogo;
          }
        ];
      };
    };
}
