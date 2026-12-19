# Rime

<sub>yes, frost on trees</sub>

Flake-based personal NixOS setup composing reusable feature and user aspect trees into host configurations, built and deployed via Colmena.

## Architecture

The aspect trees join at a host's `includes` list:

* **`features/`:** Reusable capabilities arranged as nested aspects (`features/a/b/c.nix` defines `den.aspects.a.b.c`). Directory aspects get generated `includes` from the filesystem tree, so including a directory pulls its whole subtree. Maximum depth is 3 files (`features/<a>/<b>/<c>.nix`).
* **`users/<name>/default.nix`:** User identity and user-scoped aspects mapped into `userSpecs`.
* **`hosts/<name>/`:** Host aspects (`default.nix` for aspect selection, typed `hostSpec` flags, hardware, and deployment; `facter.json` for hardware report; `secrets.yaml` for SOPS secrets).

`flake.nix` explicitly imports the root wiring (`den.nix`, `hive.nix`), auto-discovers `features/`, and loads each host's and user's `default.nix` via `import-tree`. Colmena reads the `colmenaHive` output from `hive.nix`. Determinate Nix is wired through its flake module but disabled in `features/tools/development/nix.nix` because its download hosts are unreachable here.

## Layout

```text
.
├── den.nix         # Den wiring, generated feature includes, schemas, and defaults
├── hive.nix        # Colmena hive output
├── users/          # User identity and aspects
├── features/       # Reusable nested aspects (max file depth 3)
├── hosts/<name>/   # Host aspects and hardware config
├── flake.nix       # flake-parts + import-tree entrypoint
├── flake.lock
└── .sops.yaml      # Age encryption rules
```

## Commands

```zsh
colmena build --on rime                        # Build a host locally
colmena apply --on <machine>                   # Deploy to a remote host
sudo colmena apply-local                       # Deploy to local-only host (targetHost = null)
```

## Secrets & Caches

* **Secrets:** Per-host `hosts/<name>/secrets.yaml` via `sops-nix`. Derive age key with `ssh-to-age -i /etc/ssh/ssh_host_ed25519_key.pub`, add to `.sops.yaml`, edit via `sops`.
* **Caches:** Extra binary caches (including `cache.nixos-cuda.org`) are configured in `features/tools/development/nix.nix`.

## Credits

* **Den & dendritic composition:** `den`, `flake-parts`, and `import-tree`.
* **Desktop & theming:** `nihil`, `stylix`, and `home-manager`.
* **Deployment & secrets:** `colmena` and `sops-nix`.
