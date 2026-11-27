{ ... }:
{
  den.aspects.cliphist.homeManager = { pkgs, ... }: {
    # Clipboard history backend for niri's clipboard bindings.
    home.packages = [ pkgs.cliphist ];
  };

  den.aspects.core-utils.homeManager = { pkgs, ... }: {
    # Plain CLI utilities with nothing to configure: archives, file(1), and
    # downloads. ripgrep backs the `grep` alias in terminal/zsh.nix.
    home.packages = [
      pkgs.fd
      pkgs.file
      pkgs.ripgrep
      pkgs.unzip
      pkgs.wget
      pkgs.zip
    ];
  };

  den.aspects.eza.homeManager = { pkgs, ... }: {
    # `ls`/`ll`/`tree` alias to eza in terminal/zsh.nix.
    home.packages = [ pkgs.eza ];
  };

  den.aspects.imagemagick.homeManager = { pkgs, ... }: {
    # The cursor hook recolours the fastfetch logo with magick.
    home.packages = [ pkgs.imagemagick ];
  };

  den.aspects.jq.homeManager = { pkgs, ... }: {
    # The cursor hook reads Matugen's colors.json with jq.
    home.packages = [ pkgs.jq ];
  };

  den.aspects.pipes.homeManager = { pkgs, ... }: {
    # Binary is `pipes.sh`.
    home.packages = [ pkgs.pipes ];
  };

  den.aspects.terminal-rain-lightning.homeManager = { pkgs, ... }: {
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

  den.aspects.unimatrix.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.unimatrix ];
  };

  den.aspects.wl-clipboard.homeManager = { pkgs, ... }: {
    # wl-copy/wl-paste for niri's clipboard binds.
    home.packages = [ pkgs.wl-clipboard ];
  };
}
