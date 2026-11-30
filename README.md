# Rime

A flakeless, dendritic NixOS setup. One tree defines reusable aspects, the other composes them into hosts. Generations are built locally and pushed to hosts over a Rayfish mesh network using Colmena.

## Architecture

Rime consists of two aspect trees that meet at a host's `includes` list:

* **`modules/`:** Reusable aspects that declare their own inputs alongside NixOS and Home Manager configs. Files prefixed with `_` are helpers and are skipped by `import-tree`.
* **`hosts/`:** Host aspects—each directory has a `default.nix` listing the aspects that machine receives.

Modules don't know which hosts use them, and hosts don't know how modules are defined. Adding a machine just means adding a directory to `hosts/`.

## Deployment

Build locally, apply remotely:

1. `colmena build` evaluates and builds every host locally.
2. `colmena apply --on <machine>` pushes and activates that generation over SSH via Rayfish.
3. For local-only hosts (`deployment.targetHost = null`, like `rime` while the mesh comes up), run `sudo colmena apply-local`. `colmena apply` only drives SSH nodes, so it skips local hosts and prints `All done!` without doing anything.

## Repo Layout

```text
.
├── modules/                # Reusable aspects (one file = one aspect)
│   ├── den.nix             # Framework wiring, inputs, and universal defaults
│   ├── shell/              # zsh, fzf, starship, zoxide
│   ├── terminal/           # kitty, micro
│   ├── tools/              # Standalone CLI tools, one file per program
│   └── ...                 # apps, desktop, development, gaming, host, network, security, system, user
├── hosts/<name>/           # Host aspects (auto-discovered)
│   ├── default.nix         # Aspect selection, den.hosts entry, deployment config
│   ├── facter.json         # Hardware report from nixos-facter
│   └── secrets.yaml        # Host-specific SOPS-encrypted secrets
├── npins/                  # Dependency pins (sources.json is generated)
│   └── inputs.nix          # Adapts npins into a flake-compatible inputs set
├── scripts/
│   ├── check.sh            # Parse/format check for changed files
│   └── fmt.sh              # Formats tracked Nix files with nixfmt
├── default.nix             # Entry point (evaluates modules/ and hosts/)
├── hive.nix                # Colmena hive config and host discovery
└── .sops.yaml              # Age encryption rules
```

## Common Commands

```zsh
# Build all hosts locally
colmena build

# Check syntax/formatting on changed files
./scripts/check.sh

# Deploy to a host over the mesh
colmena apply --on <machine>

# Deploy to a local-only host (deployment.targetHost = null)
sudo colmena apply-local

# Format all tracked Nix files
./scripts/fmt.sh

# Regenerate npins from declared inputs
nix-shell . -A flake-file.sh --run write-npins
```

## Adding a Machine

1. Create `hosts/<name>/default.nix` by copying the simplest existing host. Set its `reuse` list, `den.hosts.*` entry, and `den.aspects.<name>.includes`.
2. Generate a hardware report on the target machine and save it to `hosts/<name>/facter.json`:
   ```zsh
   sudo nixos-facter -o hosts/<name>/facter.json
   ```
   Reference it via `hardware.facter.reportPath = ./facter.json;`. Keep filesystems, swap, kernel modules, and the bootloader in `default.nix`.
3. Run `colmena build` to validate, then `colmena apply --on <name>` once it's on the Rayfish mesh.

## Mesh Networking (Rayfish)

> **Note:** Rayfish is pre-1.0 and experimental; protocols and configs may change between releases.

Include `modules/network/rayfish.nix` in the host's aspects, then join from the target machine:

```zsh
ray join <invite>
```

Set the machine's mesh IP as `deployment.targetHost` in `hosts/<name>/default.nix`. (`rime` currently uses `null` and deploys locally until the mesh is up.)

## Secrets

Secrets are managed with **sops-nix**. Each host keeps its own encrypted file at `hosts/<name>/secrets.yaml`

1. Get the host's `age` public key from its SSH key:
   ```zsh
   ssh-to-age -i /etc/ssh/ssh_host_ed25519_key.pub
   ```
2. Add the key to `.sops.yaml`.
3. Edit secrets via SOPS (never edit encrypted values directly):
   ```zsh
   sops hosts/<name>/secrets.yaml
   ```
