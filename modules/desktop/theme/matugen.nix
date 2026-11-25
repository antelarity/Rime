{ ... }:
{
  den.aspects.matugen.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:

    let
      cfg = config.theming.matugen;

      # Matugen takes one post_hook per template, so the registered steps are
      # chained into a single script. A failing step stops the chain, which the
      # cursor matcher relies on to report a missing palette match.
      postHook = pkgs.writeShellApplication {
        name = "matugen-post-hook";
        text = lib.concatMapStringsSep "\n" (hook: lib.getExe hook.package) (
          lib.sort (a: b: a.order < b.order) cfg.hooks
        );
      };

      renderTemplate =
        name: template:
        ''
          [templates.${name}]
          input_path = "${toString template.input}"
          output_path = "${template.output}"
        ''
        + lib.optionalString (name == cfg.hookTemplate) ''
          post_hook = "${lib.getExe postHook}"
        '';
    in
    {
      options.theming.matugen = {
        # Hooks hang off this template's post_hook, so it must be the one whose
        # output they read: the cursor template writes colors.json.
        hookTemplate = lib.mkOption {
          type = lib.types.str;
          description = "Template whose post_hook runs the registered hooks.";
        };

        templates = lib.mkOption {
          type = lib.types.attrsOf (
            lib.types.submodule {
              options = {
                input = lib.mkOption {
                  type = lib.types.either lib.types.path lib.types.str;
                  description = "Matugen template to render.";
                };
                output = lib.mkOption {
                  type = lib.types.str;
                  description = "Path Matugen renders the template to.";
                };
              };
            }
          );
          default = { };
        };

        # Explicit order beats module merge order: steps that read colors.json
        # have to run after the cursor template wrote it.
        hooks = lib.mkOption {
          type = lib.types.listOf (
            lib.types.submodule {
              options = {
                order = lib.mkOption { type = lib.types.int; };
                package = lib.mkOption { type = lib.types.package; };
              };
            }
          );
          default = [ ];
        };
      };

      # DMS appends these sections to the Matugen config it generates, so this
      # file is the single list of templates and needs no owner module of its
      # own.
      config.xdg.configFile."matugen/config.toml".text = lib.concatStringsSep "\n" (
        lib.mapAttrsToList renderTemplate cfg.templates
      );
    };
}
