{ ... }:
{
  flake.aspects.zapret.nixos = { ... }: {
    services.proxy-suite.zapret = {
      enable = true;
      # zapret2 is the engine that learns blocked sites and keeps the strategy that
      # works for each; z2k is the source whose strategies rotate per category and
      # whose site lists include the full RKN list. autoHostlist, extendedDetection,
      # stallRotation and strategyLog are on by default and left to it.
      engine = "zapret2";
      zapret2.strategySource = "z2k";
    };
  };
}
