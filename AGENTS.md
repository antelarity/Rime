# AGENTS.md

Top-level instructions for AI agents working in this repository

## Overview

Rime is a flake-based NixOS configuration using a dendritic layout with `den`, `import-tree`, `flake-parts`, and `flake-file`. Flakes evaluate Git-tracked files only; stage new files with `git add -N <path>` before building

## Architecture & Hermeticity

- `features/` owns reusable aspects, roles, and fact schema options. Each leaf file defines the aspect matching its path. Keep directory depth at two levels maximum below `features/` (e.g., `features/a/b/file.nix`). Reusable user roles live in `features/core/roles/` and grant permissions with Den user-class syntax such as `user.extraGroups`. Features read host and user facts through Den context arguments
- `hosts/<name>/default.nix` defines host facts only under `den.hosts.<system>.<name>`, including machine storage layout, host-wide regional and service settings, and secrets paths. Do not add a primary-user pointer; keep host-wide values as host facts and service owners explicit
- `users/<name>/default.nix` defines user facts only under `den.users.<name>`, such as identity, secrets paths, and password hash references
- `hive.nix` is the sole composition root. Wire host-user membership, host feature groups, user aspects, roles, and the Colmena output there. User aspects define account wiring with `den.batteries.define-user`, opt-in roles, shell policy, and `den.batteries.host-aspects`. Never place feature logic or package overrides in it
- **Strict tree isolation:** `features/` must never reference or import `hosts/`, `users/`, or `hive.nix`. `hosts/` and `users/` must never reference or import each other or `features/`. Pass values through Den schema options and context arguments, and connect trees only in `hive.nix`
- **Structural files:** Keep `flake-module.nix` and `den.nix` structural. Do not edit generated `flake.nix` by hand
- **Feature meta aspects:** `flake-module.nix` derives one meta aspect per directory under `features/`. Each meta aspect includes its direct child aspects, so `core.security` includes all security aspects while `core.security.auth` includes only auth. Do not add `default.nix` files under `features/`
- **Aspect-local inputs:** Aspects declare their own inputs with `flake-file.inputs` next to the code that consumes them; root bootstrap inputs live in `flake-module.nix`. After changing an input declaration, run `nix run .#write-flake` to regenerate `flake.nix`. Consume `inputs.<name>` directly inside the aspect instead of threading it through `den.nix`
- **Entrypoint loading:** `import-tree` loads feature leaf modules in `features/`, while `flake-module.nix` generates feature meta aspects and loads `users/*/default.nix` and `hosts/*/default.nix`
- **Upstream-first packaging:** Never write inline source patches, complex `overrideAttrs` hacks, custom `mkDerivation` expressions, or non-trivial inline scripts to work around upstream bugs. Check if newer `nixpkgs`, a flake input, or an upstream PR resolves the issue first; if a fix requires local patches or a fork, stop and report the upstream status and options instead
- **Secrets:** Never decrypt, read plaintext, or hand-edit `secrets.yaml` files; manage them only via `sops`. Hosts declare `secretsFile` and `secretsAgeKeyFile`; users declare their own `secretsFile` and optional `passwordHashSecret` mapped to a host-file key. Keep host decryption independent of any user identity

## Tooling & Context Conservation

- Prefix noisy shell commands with `rtk` (for example, `rtk git status`) to compress output
- Offload large output processing to local `qwen "<prompt>"` via stdin (for example, `nix flake show | qwen "summarize outputs"`). Use this instead of reading raw logs, diffs, or command output directly into context; it is free and saves context budget
- Use `ast-grep` for structural code queries; use `rg` for literal strings, comments, and non-code files
- **Nix diagnostics:** Run `nixf-diagnose $(git ls-files '*.nix')` from the repo root to print the same nixf warnings that nixd shows
- **Elevated permissions:** Never use `sudo`; use `pkexec` when elevated permissions are required

## Behavior, Style & Formatting

- **Directness & prose:** Never use flattery, filler openers, sycophancy, or hedging. Push back directly if a request conflicts with repository constraints or has a simpler upstream solution. Aim for ASD-STE100 style: active voice, one idea per sentence. Omit trailing periods at the end of paragraphs, list items, and commit subjects; use periods only to separate sentences within a block
- **Scope & ambiguity:** Never invent missing host or user facts; stop and ask when requirements are ambiguous. Touch only files required for the requested change
- **Minimal Nix:** Omit unused function arguments, dead boilerplate, and redundant `lib.mkDefault` wrappers
- **Encoding:** Use only standard ASCII characters in code, comments, and responses unless non-ASCII characters are strictly required (e.g., locale strings, user names) or used for intentional terminal/UI styling (e.g., Nerd Font glyphs, shell prompts, TUI elements)
- **Comments:** Write comments in all lowercase without trailing periods (`# workaround for upstream bug; remove after 25.05`). Join related clauses with semicolons instead of multiple sentences. Document only non-obvious constraints or temporary workarounds, never what code does

## Verification & Git Hygiene

- Verify host-specific changes with `rtk colmena build --on <host> 2>&1 | tail -40`
- Verify shared changes (`features/`, `hive.nix`, `den.nix`, `flake-module.nix`) across all nodes with `rtk colmena build`
- Run `nix develop` once to install the git hooks: pre-commit runs `nixfmt` and `nixf-diagnose`, pre-push runs `colmena build`
- Stage and commit your changes with a concise, imperative commit message after verification succeeds. Never leave new files only staged with `git add -N`
