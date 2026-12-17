# AGENTS.md

Top-level instructions for AI agents working in this repository.

## Overview

Rime is a flake-based NixOS configuration using a dendritic layout with `den`, `import-tree`, and `flake-parts`. Because flakes only evaluate Git-tracked files, stage new files with `git add -N <path>` before building.

## Architecture

- `features/` — reusable aspects combining NixOS and Home Manager modules. Do not hardcode user or host values here.
- `users/` — per-user aspects named after each user (language, permissions, preferences).
- `hosts/` — host-specific configuration combining `users/` and `features/` aspects into each host aspect alongside machine specific quirks (such as having bluetooth support).

## Deployment

Closures build on `rime` and deploy to target hosts via Colmena.

## Workflow

- Prefer the most nix and dendritic pattern idiomatic approaches for this repository.
- Prefix noisy shell commands with `rtk` (for example, `rtk git status`) to compress output.
- Use `ast-grep` for structural queries; use `rg` for literal strings, comments, and non-code files.
- Summarize large outputs with `qwen "<prompt>"` (accepts stdin).
- Comment only non-obvious constraints or workarounds, never what code does. Aim for ASD-STE100 style: active voice, one idea per sentence, no hedging.
- Keep responses concise and direct.
- Use web search only when it solves a problem with less context than local inspection.
- Act first, verify second. NixOS is all about fearless experimentation, so you can check your approach immediatly without worrying about breaking anything.

## Verification

- Before reporting success on configuration changes, run `rtk colmena build --on rime`.
