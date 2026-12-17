{ ... }:
{
  den.aspects.pineconemc.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.pineconemc ];
  };
}
