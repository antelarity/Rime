{ den, ... }:
{
  den.aspects.tools.includes = with den.aspects.tools; [
    ast-grep
    bat
    btop
    cliphist
    core-utils
    development
    eza
    free-search-mcp
    jq
    larpcode
    libnotify
    micro
    qwen
    rtk
    shell
    wl-clipboard
  ];
}
