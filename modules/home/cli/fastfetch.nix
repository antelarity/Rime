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
  matugenTemplate = pkgs.writeText "matugen-fastfetch.jsonc" ''
    {
      "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
      "logo": {
        "type": "kitty",
        "source": "${config.xdg.configHome}/fastfetch/images/nixos-colored.png",
        "width": 28,
        "height": 13,
        "padding": { "top": 2, "left": 2 }
      },
      "display": {
        "separator": " ",
        "color": {
          "keys": "{{colors.primary.default.hex}}",
          "title": "{{colors.primary.default.hex}}",
          "output": "{{colors.on_surface.default.hex}}",
          "separator": "{{colors.outline.default.hex}}"
        }
      },
      "modules": [
        "break",
        "break",
        { "type": "title", "keyWidth": 10 },
        "break",
        { "type": "os", "key": "\uf313 ", "keyColor": "{{colors.primary.default.hex}}" },
        { "type": "kernel", "key": "\uf17c ", "keyColor": "{{colors.primary.default.hex}}" },
        { "type": "packages", "key": "\uf487 ", "format": "{all} (nix)", "keyColor": "{{colors.primary.default.hex}}" },
        { "type": "shell", "key": "\uf120 ", "keyColor": "{{colors.primary.default.hex}}" },
        { "type": "terminal", "key": "󰆍 ", "keyColor": "{{colors.primary.default.hex}}" },
        { "type": "wm", "key": "\uf2d0 ", "keyColor": "{{colors.primary.default.hex}}" },
        { "type": "cursor", "key": "\uf245 ", "keyColor": "{{colors.primary.default.hex}}" },
        { "type": "terminalfont", "key": "\uf031 ", "keyColor": "{{colors.primary.default.hex}}" },
        { "type": "uptime", "key": "󰅐 ", "keyColor": "{{colors.primary.default.hex}}" },
        { "type": "datetime", "key": "󰃭 ", "format": "{1}-{3}-{11}", "keyColor": "{{colors.primary.default.hex}}" },
        { "type": "media", "key": "\uf001 ", "keyColor": "{{colors.primary.default.hex}}" },
        "break",
        "break"
      ]
    }
  '';
in
{
  # fastfetch's config is wallpaper-owned: Matugen renders the template below
  # into ~/.config/fastfetch/config.jsonc on every palette change, so that path
  # must not be a home-manager file. Only the package is declared.
  home.packages = [ pkgs.fastfetch ];

  # The cursor hook reads this as the recolour source; the generated PNG next to
  # it is Matugen-owned and therefore never a home-manager file.
  home.file.".config/fastfetch/images/nixos-logo.webp".source = logo;

  # Registered in the [templates.fastfetch] section of cursor.nix's Matugen
  # config, which is the single file DMS reads.
  xdg.configFile."matugen/templates/fastfetch.jsonc".source = matugenTemplate;
}