# AGENTS.md

Top-level instructions for AI agents working in this repository.

## Overview

Rime is a flake-based NixOS configuration using a dendritic layout with `den`, `import-tree`, `flake-parts`, and `flake-file`. Flakes evaluate Git-tracked files only; stage new files with `git add -N <path>` before building.

## Architecture & Hermeticity

- `features/` owns reusable aspects and fact schema options. Each file becomes an aspect. Each directory has a `default.nix` that includes its child aspects. Keep directory depth at two levels maximum (three levels to `.nix` files). Features read host and user facts through Den context arguments.
- `hosts/<name>/default.nix` defines host facts only under `den.hosts.<system>.<name>`, including machine storage layout.
- `users/<name>/default.nix` defines user facts only under `den.users.<name>`.
- `hive.nix` is the sole composition root. Wire host-user membership, host feature groups, user batteries, and the Colmena output there. Never place feature logic, package overrides, or host facts in it.
- **Strict tree isolation:** `features/` must never reference or import `hosts/`, `users/`, or `hive.nix`. `hosts/` and `users/` must never reference or import each other or `features/`. Pass values through Den schema options and context arguments, and connect trees only in `hive.nix`.
- **Structural files:** Keep `flake-module.nix` and `den.nix` structural. Do not edit generated `flake.nix` by hand.
- **Directory includes:** `den.nix` does not scan `features/`. Each directory `default.nix` lists its child aspects explicitly in `includes`.
- **Aspect-local inputs:** Aspects declare their own inputs with `flake-file.inputs` next to the code that consumes them; root bootstrap inputs live in `flake-module.nix`. After changing an input declaration, run `nix run .#write-flake` to regenerate `flake.nix`. `flake.lock` remains the revision and hash registry. Consume `inputs.<name>` directly inside the aspect instead of threading it through `den.nix`.
- **Entrypoint loading:** `import-tree` loads all files in `features/`, while `flake-module.nix` loads only `users/*/default.nix` and `hosts/*/default.nix`.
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
