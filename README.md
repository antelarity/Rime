# AspectHub

> **Status:** WIP

A flake-free, dendritic NixOS configuration hub for deploying managed systems across multiple machines.

Built on the [Den](https://github.com/denful/den) framework, `aspecthub` uses **npins** for dependency pinning, **Colmena** for remote deployments, and **Rayfish** for peer-to-peer mesh networking. Each machine is defined by a lightweight host file that composes reusable configuration aspects.

## Prerequisites

* **Nix / Lix:** `≥ 2.35` on the operator machine.
* **Colmena:** On `PATH` (or invoked via `nix run`).
* **npins:** Vendored in `npins/` and committed to the repository.

## Repository Structure

```text
.
├── modules/                # Reusable aspects (one file = one aspect)
│   └── den.nix             # Framework wiring, inputs, and universal defaults
├── hosts/<name>/           # Auto-discovered machine definitions
│   ├── default.nix         # Aspect selection, den.hosts entry, and deployment config
│   ├── hardware.nix        # Legacy hardware config (nixos-generate-config)
│   └── facter.json         # Hardware report (nixos-facter)
├── npins/                  # Dependency pins (sources.json is generated)
├── scripts/
│   ├── install-dualboot.sh # Guided dual-boot partitioning helper
│   └── fmt.sh              # treefmt wrapper
├── default.nix             # Entry point (evaluates modules/ and hosts/)
├── with-inputs.nix         # Adapts npins into a flake-compatible inputs set
├── hive.nix                # Colmena hive configuration and host discovery
├── .sops.yaml              # Age encryption rules
└── secrets.yaml            # Encrypted secrets
```

### Architecture
* **Decentralized configuration:** Aspects in `modules/` declare their own external inputs; `modules/den.nix` handles framework wiring without referencing individual machines.
* **Zero-registry host discovery:** Hosts under `hosts/` are auto-discovered. Adding a machine requires creating a directory—no central registry edits needed.
* **Serverless networking:** Machines communicate over a [Rayfish](https://github.com) mesh, deriving identity from cryptographic keys without central coordination servers or relay agents.

## Common Commands

Run from the repository root:

```zsh
# Build all hosts locally to validate changes
colmena build -f hive.nix

# Deploy configuration to a specific host
colmena apply -f hive.nix --on <host>

# Format all Nix files
./scripts/fmt.sh

# Regenerate npins from input declarations
nix-shell . -A flake-file.sh --run write-npins
```

## Adding a New Machine

Both paths result in a new `hosts/<name>/default.nix` directory that Colmena picks up automatically.

### Single-Boot (Dedicated Disk)

1. Boot the target machine from a NixOS ISO and connect it to the network.
2. Run `nixos-anywhere` from the operator machine to partition via `disko`, install NixOS, and write the hardware report:
   ```zsh
   nix run github:nix-community/nixos-anywhere -- \
     --flake .#<host> \
     --generate-hardware-config nixos-facter ./hosts/<host>/facter.json \
     root@<live-iso-ip>
   ```
3. Commit `facter.json` and `hosts/<host>/default.nix`.

### Dual-Boot (Preserve Windows)

Because `nixos-anywhere` wipes the entire disk, use the guided script to install alongside Windows:

1. In Windows, open **Disk Management**, shrink the existing partition, and leave the freed space **unallocated**.
2. Boot the target machine from a NixOS ISO.
3. Run the partitioning script (prompts for target disk and allocation size, formats/mounts Linux partitions in unallocated space, and launches the installer):
   ```zsh
   sudo ./scripts/install-dualboot.sh
   ```
4. Generate the hardware report using `nixos-facter` and commit it alongside `hosts/<host>/default.nix`.

## Mesh Transport (Rayfish)

> **Note:** Rayfish is pre-1.0 and experimental; protocols and configurations may change between releases.

Currently, `aspecthub` sets `deployment.targetHost = null` for local builds and deployments. To migrate a host onto the mesh:

1. Add `modules/network/rayfish.nix` to the host's aspect list.
2. Join the mesh from the target machine:
   ```zsh
   ray join <invite>
   ```
3. Replace `deployment.targetHost = null;` with the machine's Rayfish address in `hosts/<name>/default.nix`.

## Secrets Management

Secrets are managed via **sops-nix** and encrypted in `secrets.yaml`.

1. Extract a provisioned machine's `age` public key from its SSH host key:
   ```zsh
   ssh-to-age -i /etc/ssh/ssh_host_ed25519_key.pub
   ```
2. Add the key to the recipient list in `.sops.yaml`.
3. Re-encrypt or edit secrets via SOPS (do not edit encrypted values manually):
   ```zsh
   sops secrets.yaml
   ```

## Quirks & Caveats

* **`niri-stable` revision overlay:** `with-inputs.nix` injects the commit revision for `niri-stable` because `npins` resolves it to an annotated tag object while `niri-flake` expects the underlying commit hash.
* **Legacy hardware configs:** The `aspecthub` host still uses `hardware.nix` (`nixos-generate-config`). Newer hosts use `nixos-facter` and commit `facter.json`.
* **No CI pipeline:** Changes are validated locally with `colmena build -f hive.nix` before deployment.
