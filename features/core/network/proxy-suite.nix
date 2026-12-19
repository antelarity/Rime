{ inputs, ... }:
{
  den.aspects.core.network.proxy-suite.nixos = {
    imports = [ inputs.proxy-suite.nixosModules.default ];

    # Enable the suite once. zapret.nix and tg-ws-proxy.nix configure only their programs.
    services.proxy-suite.enable = true;
  };
}
