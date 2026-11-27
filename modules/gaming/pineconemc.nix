{ ... }:
{
  den.aspects.pineconemc.homeManager = { pkgs, ... }: {
    # ElyPrism: Prism Launcher fork with integrated Ely.by account support
    # (PineconeMC's build).
    home.packages = [ pkgs.pineconemc ];
  };
}
