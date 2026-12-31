# TODO

## iet as Nix evaluator and Colmena streaming evaluator

Reverted after benchmarking. Revisit when upstream gaps close.

Measured `nix eval --raw .#colmenaHive.nodes.rime.config.system.build.toplevel.drvPath` against Determinate Nix 3.25.0:

- iet warm cache: ~191 ms with the same drv path
- Determinate Nix: ~3622 ms
- iet cold cache: ~3.5-4.4 s, no faster than Determinate Nix at ~3.44 s

Blockers:

- iet `nix eval` does not write `.drv` files to the store; Colmena chunked evaluation returns paths that later fail to build, forcing the experimental streaming evaluator
- iet classic falls back to Nix when Determinate hardcodes `cnsa` and `provenance`; working around it with `/etc/xdg/nix/nix.conf` disables Determinate client features globally
- Colmena pins `nix-eval-jobs` at build time with `lib.getExe`, requiring a custom Colmena override and CLI wrapper to append `--evaluator streaming` only to supported subcommands
- iet is pinned to an unreleased commit for `nix eval --apply` (PR #933)

Remove the workarounds once iet writes drv files from `nix eval` or Colmena supports streaming without a wrapper, and when a release includes `--apply`
