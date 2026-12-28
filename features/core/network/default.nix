{ den, ... }:
{
  den.aspects.core.network.includes = with den.aspects.core.network; [
    bore-cli
    network
    xrat
  ];
}
