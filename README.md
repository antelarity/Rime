# Rime (Still WIP =P)

Flakeless dendritic NixOS setup. One tree defines reusable modules (`modules/`), the other composes them into hosts (`hosts/`). Both auto discovered. Generations build locally and deploy over a Rayfish mesh via Colmena.

## Architecture

Two aspect trees join at a host's `includes` list:

* **`modules/`:** Reusable aspects declaring their own inputs alongside NixOS and Home Manager configs. `_`-prefixed files are helpers skipped by `import-tree`.
* **`hosts/<name>/`:** Host aspects (`default.nix` for aspect selection/hardware/deployment, `facter.json` for hardware report, `secrets.yaml` for SOPS secrets).

## Layout

```text
.
├── modules/        # Reusable modules
├── hosts/<name>/   # Host aspects
├── npins/          # Dependency pins (sources.json + inputs.nix adapter)
├── scripts/        # check.sh, fmt.sh
├── default.nix     # Entry point
├── hive.nix        # Colmena hive & host discovery
└── .sops.yaml      # Age encryption rules
```

## Commands

```zsh
colmena build                                  # Build all hosts locally
colmena apply --on <machine>                   # Deploy to a mesh host
sudo colmena apply-local                       # Deploy to local-only host (targetHost = null)
./scripts/check.sh                             # Parse/format check on changed files
./scripts/fmt.sh                               # Format tracked Nix files
nix-shell . -A flake-file.sh --run write-npins # Regenerate npins from aspect inputs
```

## Mesh & Secrets

* **Rayfish:** Still experimental. Include `modules/network/rayfish.nix`, join via `ray join <invite>`, and set the mesh IP in `deployment.targetHost`.
* **Secrets:** Per-host `hosts/<name>/secrets.yaml` via `sops-nix`. Derive age key with `ssh-to-age -i /etc/ssh/ssh_host_ed25519_key.pub`, add to `.sops.yaml`, edit via `sops`.
