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

      # fastfetch parses hex colours into 24-bit SGR itself, so the palette
      # stays as hex values instead of literal escape codes. Only the colour
      # fields are substituted; logo/modules/separator are preserved verbatim.
      render =
        colors:
        builtins.replaceStrings
          [ "@configHome@" "@keys@" "@title@" "@separator@" ]
          [ config.xdg.configHome colors.keys colors.title colors.separator ]
          (builtins.readFile ./fastfetch.jsonc);
    in
    {
      home.packages = [ pkgs.fastfetch ];

      # The vendored webp the logo references; never generated/owned elsewhere.
      home.file.".config/fastfetch/images/nixos-logo.webp".source = logo;

      # fastfetch has no live reload; it reads the config on next launch. A
      # symlink, not a store copy, so the next launch after a theme switch reads
      # the freshly written state file without a rebuild.
      xdg.configFile."fastfetch/config.jsonc".source =
        config.lib.file.mkOutOfStoreSymlink "${config.xdg.stateHome}/rime/active/fastfetch.conf";

      # Register the rendered configs so rime-theme-apply writes them to
      # $XDG_STATE_HOME/rime/active/fastfetch.conf for the symlink above.
      rime.theme.apps.fastfetch = {
        write = "mkOutOfStoreSymlink";
        dark = render config.rime.theme.palette.dark.fastfetch;
        light = render config.rime.theme.palette.light.fastfetch;
        reload = "";
      };
    };
}
