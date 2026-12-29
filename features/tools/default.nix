{ den, ... }:
{
  den.aspects.tools.includes = with den.aspects.tools; [
    bat
    btop
    cliphist
    core-utils
    development
    free-search-mcp
    larpcode
    libnotify
    micro
    qwen
    shell
    wl-clipboard
  ];
}
