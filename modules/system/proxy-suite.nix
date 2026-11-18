{ ... }:
{
  flake.aspects.proxy-suite.nixos = { inputs, ... }: {
    imports = [ inputs.proxy-suite.nixosModules.default ];

    # The suite's own switch, stated once: zapret.nix and tg-ws-proxy.nix only
    # configure their program.
    services.proxy-suite.enable = true;
  };
}
