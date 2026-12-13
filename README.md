# Rime (Still WIP =P)

Flake-based dendritic NixOS setup. Features (WHAT) and users (WHO) are reusable aspect trees composed into hosts (WHERE). Generations build locally and deploy over a Rayfish mesh via Colmena.

## Architecture

The aspect trees join at a host's `includes` list:

* **`features/`:** Reusable capabilities declaring their own NixOS and Home Manager configs. `_`-prefixed files are helpers skipped by `import-tree`.
* **`users/<name>.nix`:** User identity and user-scoped aspects.
* **`hosts/<name>/`:** Host aspects (`default.nix` for aspect selection/hardware/deployment, `facter.json` for hardware report, `secrets.yaml` for SOPS secrets).

`flake.nix` explicitly imports the root wiring (`den.nix`, `hive.nix`, `users/antelarity.nix`) and auto-discovers `features/` plus each host's `default.nix` via `import-tree`. Colmena reads the `colmenaHive` output from `hive.nix`. Determinate Nix is wired through its flake module but disabled in `features/development/nix.nix` because its download hosts are unreachable here.

## Layout

```text
.
├── den.nix         # Den wiring and defaults
├── hive.nix        # Colmena hive output
├── users/          # User identity (WHO)
├── features/       # Reusable aspects (WHAT)
├── hosts/<name>/   # Host aspects (WHERE)
├── flake.nix       # flake-parts + import-tree entrypoint
├── flake.lock
├── npins.bak/      # old npins fallback (ignored)
└── .sops.yaml      # Age encryption rules
```

## Commands

```zsh
colmena build --on rime                        # Build a host locally
colmena apply --on <machine>                   # Deploy to a mesh host
sudo colmena apply-local                       # Deploy to local-only host (targetHost = null)
```

## Mesh & Secrets

* **Rayfish:** Still experimental. Include `features/network/rayfish.nix`, join via `ray join <invite>`, and set the mesh IP in `deployment.targetHost`.
* **Secrets:** Per-host `hosts/<name>/secrets.yaml` via `sops-nix`. Derive age key with `ssh-to-age -i /etc/ssh/ssh_host_ed25519_key.pub`, add to `.sops.yaml`, edit via `sops`.
* **Caches:** `nix.settings` includes `cache.nixos-cuda.org` for unfree CUDA packages. If building before activating, add that cache to your local `nix.conf`.
