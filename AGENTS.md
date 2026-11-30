# AGENTS.md

- **Stack:** Flakeless NixOS (`hive.nix` + `npins`). **Never** create `flake.nix` or run `nix flake` commands.
- **Dendritic & Declarative:** Strictly keep aspects isolated (no cross-aspect coupling or hardcoded paths; join only at `hosts/*/default.nix`) and use idiomatic declarative NixOS patterns.
- **Root:** `pkexec <cmd>` only. Never `sudo` (hangs detached shells).
- **Stop & Notify:** On any blocker, ambiguity, multiple choices, or prompt deviation, **stop immediately**, do not guess, and run: `notify-send "Rime agent" "<1-line summary>"`.
- **Fearless Nix:** Repo is git-tracked and Nix generations are atomic/rollback-safe. You cannot brick the system—edit directly and test fast (`colmena build --on <host>`).
- **Token Budget:** You are strictly token-limited. Never read whole files, dump full logs, or run broad web/doc fetches. Use `grep -nE`, slice outputs (`| tail -n 30`), and reply in terse bullets.
