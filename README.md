# Rime (Still WIP =P)

Flake-based dendritic NixOS setup. One tree defines reusable modules (`modules/`), the other composes them into hosts (`hosts/`). Both auto discovered. Generations build locally and deploy over a Rayfish mesh via Colmena.

## Architecture

Two aspect trees join at a host's `includes` list:

* **`modules/`:** Reusable aspects declaring their own NixOS and Home Manager configs. `_`-prefixed files are helpers skipped by `import-tree`.
* **`hosts/<name>/`:** Host aspects (`default.nix` for aspect selection/hardware/deployment, `facter.json` for hardware report, `secrets.yaml` for SOPS secrets).

`flake.nix` uses `flake-parts` + `import-tree`; Colmena reads the `colmenaHive` output. Determinate Nix is wired through its flake module but disabled in `modules/development/nix/nix-tools.nix` because its download hosts are unreachable here.

## Layout

```text
.
├── modules/        # Reusable modules
├── hosts/<name>/   # Host aspects
├── scripts/        # check.sh, fmt.sh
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
./scripts/check.sh                             # Parse/format check on changed files
./scripts/fmt.sh                               # Format tracked Nix files
```

## Mesh & Secrets

* **Rayfish:** Still experimental. Include `modules/network/rayfish.nix`, join via `ray join <invite>`, and set the mesh IP in `deployment.targetHost`.
* **Secrets:** Per-host `hosts/<name>/secrets.yaml` via `sops-nix`. Derive age key with `ssh-to-age -i /etc/ssh/ssh_host_ed25519_key.pub`, add to `.sops.yaml`, edit via `sops`.
* **Caches:** `nix.settings` includes `cache.nixos-cuda.org` for unfree CUDA packages. If building before activating, add that cache to your local `nix.conf`.
