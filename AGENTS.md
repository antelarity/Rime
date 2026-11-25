# AGENTS.md

Binding instructions for AI coding agents working in this repository. Read completely before acting.

> **Status:** WIP

## Repository Overview

A flake-free, dendritic NixOS configuration hub built on [Den](https://github.com/denful/den). Uses **npins** for pinning, **with-inputs** for flake-compatible input resolution, **Colmena** for deployments, and **Rayfish** (experimental) for mesh transport.

The hub is two independent dendritic trees:

* **`modules/` — the capability tree.** Each file is one reusable aspect (`den.aspects.<name>`) that declares the inputs it needs. Aspects compose by including other aspects.
* **`hosts/` — the machine tree.** Each directory is one machine (the hub's own hosts and friends'), described by a `default.nix` that names the aspects it receives. A directory's existence is its registration.

The trees meet only at a host's `includes` list. Generations are built on the hub and applied to peers over the Rayfish mesh.

Lix is the assumed `nix` implementation. The single acceptance gate is `colmena build -f hive.nix`.

## Bias to Action

Edit first, verify second, think only as much as the task needs.

* **The repo is git-tracked from creation.** Nothing you do is hard to undo. Experiment freely; a wrong edit costs one `git --no-pager diff` away from correction.
* **NixOS is declarative.** Mistakes surface at `colmena build`, not on a running machine. The build is the safe place to be wrong.
* **Act on the first reasonable plan.** Do not deliberate over file layouts, naming, or hypothetical edge cases. Make the edit you believe is right and let the build tell you if it is.
* **No analysis paralysis.** If you have read enough to act, act. Do not re-read, re-confirm, or re-derive what you already know. Waiting for certainty is itself a failure mode.
* **Build early and often.** Running `colmena build -f hive.nix` mid-task is cheap and resolves uncertainty faster than any amount of reasoning.

## Deployment Model

Build here, apply there:

1. `colmena build -f hive.nix` builds every host's generation locally on the hub. This is the only gate.
2. `colmena apply -f hive.nix --on <machine>` ships and activates that generation on the target. Transport is the Rayfish mesh: peers authenticate with cryptographic identity and talk directly, with no coordination server, relay, or central inventory.

`aspecthub` currently applies locally (`deployment.targetHost = null`) while the mesh is being brought up.

## Core Invariant: Zero Centralization

Configuration lives strictly where it is used. Any change that introduces a central list, registry, or coordination file is invalid.

* **Aspects:** Files in `modules/` declare their own external inputs (`flake-file.inputs.<name>`) inside the consuming file. Framework inputs (`nixpkgs`, `den`, `import-tree`, `flake-file`, `with-inputs`) belong exclusively in `modules/den.nix`.
* **Machines:** Auto-discovered from `hosts/*/default.nix` — never listed elsewhere.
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
7. **Never introduce a general-purpose Nix workflow helper (e.g. `nh`).** Colmena is the deployment and build interface.
8. **Never commit changes** unless explicitly instructed.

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
* **Ask when blocked:** If the handoff lacks a required file path or target, stop and ask the operator instead of exploring the tree. This is the only valid reason to pause; a missing path is not an invitation to search the whole repo.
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
