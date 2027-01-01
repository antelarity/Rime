{ ... }:
{
  den.aspects.ai.mcp.free-search-mcp.homeManager =
    { pkgs, ... }:
    let
      lib = pkgs.lib;
      free-search-mcp = pkgs.stdenvNoCC.mkDerivation {
        pname = "free-search-mcp";
        version = "1.0.1";
        src = pkgs.fetchurl {
          url = "https://github.com/sweetcornna/free-search-mcp/releases/download/v1.0.1/free-search-mcp-1.0.1-linux-x86_64.tar.gz";
          hash = "sha256-kbUdh7VfQws1uzFJdUF1jQ5VnKIfa1XZgUpi+zsaw3A=";
        };
        sourceRoot = ".";
        nativeBuildInputs = [ pkgs.autoPatchelfHook ];
        buildInputs = [ pkgs.stdenv.cc.cc.lib ];
        dontBuild = true;
        dontStrip = true;
        installPhase = ''
          runHook preInstall
          install -Dm755 free-search-mcp $out/bin/free-search-mcp
          ln -s free-search-mcp $out/bin/search-mcp
          runHook postInstall
        '';
        meta = {
          description = "Local-first, keyless web search, fetch, and document reading MCP server";
          homepage = "https://github.com/sweetcornna/free-search-mcp";
          license = lib.licenses.mit;
          mainProgram = "free-search-mcp";
        };
      };
    in
    {
      home.packages = [ free-search-mcp ];
    };
}
