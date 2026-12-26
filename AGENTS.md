# AGENTS.md

Top-level instructions for AI agents working in this repository.

## Overview

Rime is a flake-based NixOS configuration using a dendritic layout with `den`, `import-tree`, and `flake-parts`. Flakes evaluate Git-tracked files only; stage new files with `git add -N <path>` before building.

## Architecture & Hermeticity

- `features/` — reusable aspects combining NixOS and Home Manager modules. Keep directory depth at two levels maximum (three levels to `.nix` files) so `den.nix` auto-generates directory aspects. Features own their schema options and read values from Den context arguments.
- `users/` — per-user entities and aspects in `users/<name>/default.nix`.
- `hosts/` — host-specific entities and aspects in `hosts/<name>/default.nix`.
- **Strict aspect isolation:** `hosts/` and `users/` compose aspects via `den.aspects.*` and `den.batteries.*`. Aspects in `features/` must never reference or import `hosts/` or `users/` aspects directly. Aspects in `hosts/` and `users/` must never import or reference each other directly. Pass data exclusively through declared Den context options.
- **Single-purpose structural files:** Keep `flake.nix`, `den.nix`, and `hive.nix` purely structural. Never place feature logic, package overrides, or host-specific settings in them.
- **Scoped inputs:** Keep flake inputs in `flake.nix` (standard Nix requirement) and consume `inputs.<name>` directly inside the aspect that needs them rather than threading them through `den.nix`.
- **Entrypoint loading:** `import-tree` loads all files in `features/`, while `flake.nix` loads only `users/*/default.nix` and `hosts/*/default.nix`.
- **Secrets:** Never decrypt, read plaintext, or hand-edit `secrets.yaml` files; manage them only via `sops`.

## Tooling & Context Conservation

- Prefix noisy shell commands with `rtk` (for example, `rtk git status`) to compress output.
- Offload large output processing to local `qwen "<prompt>"` via stdin (for example, `nix flake show | qwen "summarize outputs"`). Use this instead of reading raw logs, diffs, or command output directly into context; it is free and saves context budget.
- Use `ast-grep` for structural code queries; use `rg` for literal strings, comments, and non-code files.
- Use web search only when local inspection requires more context.

## Style & Formatting

- **ASCII only:** Use only standard ASCII characters in code and responses unless non-ASCII characters are strictly required (such as locale strings or user names).
- **Comments:** Write comments in all lowercase (`# non-obvious constraint`). Comment only non-obvious constraints or temporary workarounds, never what code does.
- **Prose:** Aim for ASD-STE100 style: active voice, one idea per sentence, no hedging. Keep responses concise and direct.

## Verification

- Before reporting success on configuration changes, run `rtk colmena build --on rime`.
