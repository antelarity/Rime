# AspectHub

> **Status:** WIP

A flake-free, dendritic NixOS configuration hub. One tree grows reusable
capabilities, the other grows machines. Generations are built locally on the
hub and pushed to peers over a Rayfish mesh with Colmena.

## Two Dendritic Trees

AspectHub is deliberately two independent trees that meet only at a host's
`includes` list:

* **`modules/` — the capability tree.** Each aspect lives in one file
  (`den.aspects.<name>`) and declares the external inputs it needs. Files prefixed
  with `_` are helpers and are skipped by import-tree. Aspects include other
  aspects, so a small leaf can pull in an entire stack.
* **`hosts/` — the machine tree.** Each directory is one machine — yours or a
  friend's — described by a `default.nix` that lists the aspects that machine
  receives. A directory's existence is its registration; there is no inventory
  to edit.

No aspect knows which machines use it, and no machine definition lives in
`modules/`. Adding a friend means adding a leaf to `hosts/`.

## Deployment Model

Build here, apply there:

1. `colmena build -f hive.nix` evaluates and builds every host's generation on
   the hub. This is the only validation gate.
2. `colmena apply -f hive.nix --on <machine>` ships and activates that
   generation on the target over SSH. Transport is the Rayfish mesh: peers
   authenticate with cryptographic keys and talk directly, with no coordination
   server or relay. Add `--build-on local` to build on the hub and copy the
   closure instead of building on the peer.
3. For a local-only host (`deployment.targetHost = null`, e.g. `aspecthub` while
   the mesh comes up), deploy with `sudo colmena apply-local -f hive.nix`.
   `colmena apply` only drives SSH nodes, so it silently skips such hosts and
   prints `All done!` without doing anything.

A friend's machine is just a leaf: create `hosts/<friend>/default.nix`, list
the aspects they need, then build and apply.

## Prerequisites

* **Nix / Lix** with flakes and `nix-command` enabled on the hub.
* **Colmena** on `PATH` (or run it via `nix run`).
* **npins** vendored under `npins/` and committed to the repository.

## Repository Structure

```text
.
├── modules/                # Capability tree (one file = one aspect)
│   ├── den.nix             # Framework wiring, inputs, and universal defaults
│   ├── shell/              # Interactive shell: zsh, fzf, starship, zoxide
│   ├── terminal/           # Terminal emulator & editor: kitty, micro
│   ├── tools/              # Standalone CLI utilities, one file per program
│   │                       #   (libnotify provides notify-send for DMS alerts)
│   └── ...                 # apps, desktop, development, gaming, host, network,
│                           #   security, system, user
├── hosts/<name>/           # Machine tree (auto-discovered)
│   ├── default.nix         # Aspect selection, den.hosts entry, deployment config
│   ├── facter.json         # Hardware report from nixos-facter (source of truth)
│   └── secrets.yaml        # This host's SOPS-encrypted secrets
├── npins/                  # Dependency pins (sources.json is generated)
│   └── inputs.nix          # Adapts npins into a flake-compatible inputs set
├── scripts/
│   ├── check.sh            # Fast parse/format check for changed files
│   ├── install-dualboot.sh # Guided dual-boot partitioning/install helper
│   └── fmt.sh              # Formats tracked Nix files with nixfmt
├── default.nix             # Entry point (evaluates modules/ and hosts/)
├── hive.nix                # Colmena hive configuration and host discovery
└── .sops.yaml              # Age encryption rules
```

## Common Commands

Run from the hub:

```zsh
# Build every host locally (the sole gate)
colmena build -f hive.nix

# Build one host while iterating
colmena build -f hive.nix --on aspecthub

# Fast parse/format check for changed files
./scripts/check.sh

# Apply a host's generation over the mesh
colmena apply -f hive.nix --on <machine>

# Apply a local-only host (deployment.targetHost = null)
sudo colmena apply-local -f hive.nix

# Format all tracked Nix files
./scripts/fmt.sh

# Regenerate npins from the inputs declared across the tree
nix-shell . -A flake-file.sh --run write-npins
```

## Adding a Machine

1. Create `hosts/<name>/default.nix`. Copy the simplest existing host, then set
   its `reuse` list, `den.hosts.*` entry, and `den.aspects.<name>.includes`. For
   a friend, list only the aspects that machine should receive.
2. Generate the hardware report on the target and place it in `hosts/<name>/`:

   ```zsh
   sudo nixos-facter -o hosts/<name>/facter.json
   ```

   The host consumes it with `hardware.facter.reportPath = ./facter.json;`.
   Filesystems, swap, kernel modules, and the bootloader stay in the host's
   `default.nix`.

3. `colmena build -f hive.nix` to validate, then
   `colmena apply -f hive.nix --on <name>` once the machine has a Rayfish
   address.

### Dual-Boot (Preserve Windows)

To install alongside an existing Windows install instead of wiping the disk:

1. In Windows, shrink the target partition with **Disk Management** and leave
   the freed space **unallocated**.
2. Boot the machine from a NixOS ISO.
3. Run the guided script, which partitions the unallocated space, formats and
   mounts the Linux partitions, generates a facter hardware report, and installs:

   ```zsh
   sudo ./scripts/install-dualboot.sh
   ```

4. Copy the generated `facter.json` into `hosts/<name>/` and commit it with the
   host file.

## Mesh Transport (Rayfish)

> **Note:** Rayfish is pre-1.0 and experimental; protocols and configuration may
> change between releases.

A host joins the mesh by including the Rayfish aspect
(`modules/network/rayfish.nix`). Join from the target machine:

```zsh
ray join <invite>
```

Then set the machine's mesh address as its `deployment.targetHost` in
`hosts/<name>/default.nix`. `aspecthub` currently sets `deployment.targetHost =
null`, so it is applied locally with `sudo colmena apply-local -f hive.nix`
while the mesh is brought up.

## Secrets Management

Secrets are managed with **sops-nix**. Each host owns its own encrypted file at
`hosts/<name>/secrets.yaml` and points to it from its `default.nix`
(`secretsFile = ./secrets.yaml;`), so one machine's keys and values never leak
into another's.

1. Extract a provisioned machine's `age` public key from its SSH host key:

   ```zsh
   ssh-to-age -i /etc/ssh/ssh_host_ed25519_key.pub
   ```

2. Add the key to the recipient list in `.sops.yaml`.
3. Edit a host's secrets through SOPS; never edit the encrypted values by hand:

   ```zsh
   sops hosts/<name>/secrets.yaml
   ```

## Notes

* **`niri-stable` revision overlay:** `npins/inputs.nix` injects a commit
  revision for `niri-stable` because npins resolves it to an annotated tag while
  `niri-flake` expects the underlying commit.
* **Desktop notifications:** `modules/tools/libnotify.nix` installs
  `notify-send`; DMS owns `org.freedesktop.Notifications` and renders the popups.
  Scripts and background agents use it to surface work to the operator.
* **No CI:** `colmena build -f hive.nix` is the only validation gate; run it
  before deploying.
