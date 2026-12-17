{ inputs, ... }:
{
  den.aspects.cordial.homeManager = { pkgs, ... }: {
    # Native Roblox runtime (Android x86-64 build via mcpelauncher).
    # Flake requires ?submodules=1 — the build panics without
    # third_party/mcpelauncher-linker.
    home.packages = [ inputs.cordial.packages.${pkgs.system}.default ];
  };
}
