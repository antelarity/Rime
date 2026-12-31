{ inputs, lib, ... }:
let
  # iets nix eval does not write drv files; colmena streaming uses nix-eval-jobs which does
  # remove when upstream defaults to streaming or iets writes drvs from nix eval
  colmenaFor =
    pkgs:
    let
      ietsPackage = inputs.iets.packages.${pkgs.stdenv.system}.default;
      determinateNix = inputs.determinate.inputs.nix.packages.${pkgs.stdenv.system}.default;
      nixPackage = inputs.iets.lib.mkClassic pkgs ietsPackage determinateNix;
      # colmena pins lib.getExe of nix-eval-jobs; the classic wrapper defaults to bin/nix
      nixEvalJobs = nixPackage // {
        meta = (nixPackage.meta or { }) // {
          mainProgram = "nix-eval-jobs";
        };
      };
      colmena = pkgs.colmena.override { nix-eval-jobs = nixEvalJobs; };
    in
    pkgs.writeShellScriptBin "colmena" ''
      args=("$@")
      i=0
      while (( i < ''${#args[@]} )); do
        case "''${args[i]}" in
          -f|--config|--color|--spinner)
            i=$(( i + 2 ))
            ;;
          --nix-option)
            i=$(( i + 3 ))
            ;;
          --config=*|--color=*|--spinner=*|--show-trace|--impure)
            i=$(( i + 1 ))
            ;;
          build|apply|upload-keys)
            exec ${lib.getExe colmena} "$@" --evaluator streaming
            ;;
          *)
            exec ${lib.getExe colmena} "$@"
            ;;
        esac
      done
      exec ${lib.getExe colmena} "$@"
    '';
in
{
  perSystem = { pkgs, ... }: {
    packages.colmena-iets = colmenaFor pkgs;
  };

  den.aspects.tools.development.colmena.homeManager = { pkgs, ... }: {
    home.packages = [ (colmenaFor pkgs) ];
  };
}
