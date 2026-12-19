{ ... }:
{
  den.aspects.apps.gaming.pineconemc.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.pineconemc ];
  };
}
