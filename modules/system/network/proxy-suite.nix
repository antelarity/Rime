{ inputs, ... }:
{
  flake.aspects.proxy-suite.nixos = {
    imports = [ inputs.proxy-suite.nixosModules.default ];

    # The suite's own switch, stated once: zapret.nix and tg-ws-proxy.nix only
    # configure their program.
    services.proxy-suite.enable = true;
  };

  flake-file.inputs.proxy-suite = {
    url = "github:FUFSoB/proxy-suite-flake";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
