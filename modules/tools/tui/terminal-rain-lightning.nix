{ ... }:
{
  flake.aspects.terminal-rain-lightning.homeManager = { pkgs, ... }: {
    # Not in nixpkgs: upstream ships only a pyproject.toml plus the plain
    # buildPythonApplication derivation this follows. Its sounds are optional and
    # played through ffplay, which is not pulled in, so `--sound` stays off.
    home.packages = [
      (pkgs.python3Packages.buildPythonApplication {
        pname = "terminal-rain-lightning";
        version = "0.1.0";

        src = pkgs.fetchFromGitHub {
          owner = "rmaake1";
          repo = "terminal-rain-lightning";
          rev = "cc3aa19e1e9aec628a608b0ca6b7c475cce98c05";
          hash = "sha256-GJvGnvo78l4RK2Y9ACbqOXHLQkNtIwIktbm/FK1vOcc=";
        };

        format = "pyproject";
        propagatedBuildInputs = [ pkgs.python3Packages.setuptools ];
      })
    ];
  };
}
