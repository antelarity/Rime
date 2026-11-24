# EXPERIMENTAL: the upstream Rayfish NixOS module is still WIP. This aspect is a
# stub that wraps the `ray` CLI and joins a mesh; it is never load-bearing and
# is never included by den.default. Hosts opt in via den.aspects.<host>.
{ ... }:
{
  den.aspects.rayfish.nixos =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.services.rayfish;
    in
    {
      options.services.rayfish = {
        enable = lib.mkEnableOption "the experimental Rayfish mesh transport";
        package = lib.mkOption {
          type = lib.types.package;
          default = pkgs.writeShellScriptBin "ray" ''
            echo "rayfish: experimental stub; replace with the real package" >&2
            exit 0
          '';
          description = "Package providing the `ray` CLI.";
        };
        mesh = lib.mkOption {
          type = lib.types.str;
          default = "default";
          description = "Mesh name this host joins.";
        };
      };

      # Including this aspect opts the host into the mesh. `mkDefault` keeps an
      # escape hatch: a host can still set `services.rayfish.enable = false;`.
      config = lib.mkMerge [
        { services.rayfish.enable = lib.mkDefault true; }

        (lib.mkIf cfg.enable {
          systemd.services.rayfish = {
            description = "Rayfish mesh transport (experimental)";
            wantedBy = [ "multi-user.target" ];
            wants = [ "network-online.target" ];
            after = [ "network-online.target" ];
            serviceConfig = {
              Type = "oneshot";
              RemainAfterExit = true;
              ExecStart = "${cfg.package}/bin/ray join ${cfg.mesh}";
              Restart = "no";
            };
          };

          environment.systemPackages = [ cfg.package ];
        })
      ];
    };
}
