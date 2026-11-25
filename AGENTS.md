# AGENTS.md

Binding instructions for AI coding agents working in this repository. Read completely before acting.

> **Status:** WIP

## Repository Overview

A flake-free, aspect-oriented NixOS configuration hub built on [Den](https://github.com/denful/den). Uses **npins** for pinning, **with-inputs** for flake-compatible input resolution, **Colmena** for deployments, and **Rayfish** (experimental) for mesh transport. Currently, `aspecthub` deploys locally (`deployment.targetHost = null`).

Lix is the assumed `nix` implementation. The single acceptance gate is `colmena build -f hive.nix`.

## Core Invariant: Zero Centralization

Configuration lives strictly where it is used. Any change that introduces a central list, registry, or coordination file is invalid.

* **Inputs:** Aspects in `modules/` declare their own external inputs (`flake-file.inputs.<name>`) inside the consuming file. Framework inputs (`nixpkgs`, `den`, `import-tree`, `flake-file`, `with-inputs`) belong exclusively in `modules/den.nix`.
* **Hosts:** Auto-discovered from `hosts/*/default.nix` — never listed elsewhere.
* **Pins:** Recorded only in `npins/sources.json`.
* **Networking:** Machines authenticate via cryptographic identity without coordination servers.

## File-Shape Contract

| Path | Permitted Contents | Prohibited Contents |
| :--- | :--- | :--- |
| `modules/**/*.nix` | One reusable aspect per file (`den.aspects.<name>`); `flake-file.inputs.<name>` for aspect dependencies | Host/user names, machine hardware, `deployment.*` |
| `modules/den.nix` | Framework wiring only (`den.flakeModule`, `flake-file.flakeModules.npins`, framework `flake-file.inputs`, `den.migrations.*`, `den.default`) | `den.hosts.*`, `den.aspects.<host\|user>`, aspect lists, host/user names |
| `hosts/<name>/default.nix` | `reuse` list, `den.hosts.*`, `den.aspects.<host>` (`includes`, `nixos.imports`, boot, `deployment.*`), `den.aspects.<user>.includes` | Reusable aspect definitions |
| `hosts/<name>/hardware.nix` or `facter.json` | Generated machine hardware configuration/report | Reusable configuration |
| `npins/` | Generated pin metadata (`sources.json`) | Manual edits |
| `default.nix` | `lib.evalModules` over `modules/` and `hosts/` | Host-specific configuration |
| `with-inputs.nix` | `npins` → flake-compatible `inputs` adapter | Host configuration |
| `hive.nix` | Colmena `meta`, `defaults`, `import-tree` host discovery | Host names, host-specific configuration |
| `.sops.yaml`, `secrets.yaml` | Age encryption rules, encrypted secrets | Plaintext secrets |
| `scripts/` | Partitioning and formatting helpers | Nix configuration |

## Hard Prohibitions

1. **Never create `flake.nix` or `flake.lock`.** Colmena switches to flake mode if `flake.nix` exists; its absence forces `hive.nix` mode.
2. **Never hand-edit `npins/sources.json`.** Regenerate via `nix-shell . -A flake-file.sh --run write-npins`.
3. **Never declare external inputs outside the consuming file.**
4. **Never hand-edit `hardware.nix` or `facter.json`.** Regenerate via `nixos-generate-config` or `nixos-facter`; put manual overrides in the host's aspect.
5. **Never register hosts in `hive.nix` or `modules/den.nix`.** Adding a host means creating `hosts/<name>/default.nix`.
6. **Never place host-specific config in `modules/`.** Anything naming a host/user or setting `deployment.*` belongs in `hosts/<name>/default.nix`.
7. **Never commit changes** unless explicitly instructed.

## Verification Gate

Run once after substantive edits:

```zsh
colmena build -f hive.nix
```

The output must end with `All done!`. Fix any errors and re-run before reporting completion.

## Handoff & Context Rules

* **Trust the handoff:** Do not re-read files solely to confirm a prior agent's summary.
* **Read minimally:** Open only the exact files required for your edit (typically ≤ 3 files). Never read `modules/den.nix`, `hive.nix`, `default.nix`, or `with-inputs.nix` just to "build context."
* **Check surgically:** Use targeted searches instead of reading whole files:
  ```zsh
  command grep -nE "<pattern>" <file>
  ```
* **Verify once:** Do not re-run `colmena build` if the handoff reports it passing and your edits did not affect Nix evaluation.
* **Ask when blocked:** If the handoff lacks a required file path or target, stop and ask the operator instead of exploring the tree.
* **Do not echo the handoff:** Never summarize the handoff back to the operator.

## Token Economy

* **Log in one line per action:** State what changed and the outcome (e.g., `edited hosts/aspecthub/default.nix: set deployment.targetHost`).
* **Omit reasoning chains:** Reason internally; output only actions and results.
* **Output minimal diffs:** Do not re-print entire files unless asked; show only changed lines.
* **Read once:** Never read the same file twice in one session, and never re-read a file after editing to verify it.
* **Avoid duplicate output:** Never print both raw command output and a summary of it.

## Known Deviations (Do Not Alter)

1. **`niri-stable` overlay in `with-inputs.nix`:** `npins` resolves `niri-stable` to an annotated tag object while `niri-flake` expects the underlying commit hash. The overlay injects the commit revision; removing it breaks evaluation.
2. **`deployment.targetHost = null` on `aspecthub`:** Temporary bootstrap setting until Rayfish is deployed. Do not replace with an IP or hostname.
3. **`hardware.nix` on `aspecthub`:** Legacy `nixos-generate-config` output. Newer hosts use `nixos-facter` (`facter.json`). Do not migrate without instruction.
4. **No CI:** Local `colmena build -f hive.nix` is the sole validation gate.

## Priority Order

If context constraints require trimming rules, preserve them in this exact order:

1. Never create `flake.nix` or `flake.lock`.
2. Never hand-edit `npins/sources.json`.
3. Declare inputs only in the consuming aspect.
4. Define hosts only under `hosts/`; never in `hive.nix` or `modules/den.nix`.
5. Ensure `colmena build -f hive.nix` ends with `All done!` before finishing.
6. Trust the handoff; do not re-read files to confirm it.
7. Log one line per action.
