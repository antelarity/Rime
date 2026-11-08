# AGENTS.md — MD3E NixOS Declarative Rice

> Written for AI agents. Terse, imperative, no filler. Read the whole file before editing anything.

## 0. Agent Contract (read first)

**The user is on a very tight token budget.** Every token is expensive for them. Treat verbosity as a bug:
- Answer first, explain only if asked. No preamble, no restating the task, no "I will now…".
- Read only what you need: `start_line`/`end_line` on big files, `grep` for symbols.
- Batch independent reads/searches into one round of tool calls.
- Never dump full logs or file contents to the user. Quote only relevant lines.
- Never re-read a file right after writing/editing it.
- No speculative refactors, no "while I'm here" changes.
- Final messages: what changed, which files, what was validated.

**Loop guard — hard rule.** If a command or fix fails **twice in a row** (same or similar error):
1. STOP. Show the failing command + key error lines only.
2. State your best hypothesis and at most 2 options.
3. Ask the user how to proceed.

Never attempt a third blind retry. Retry loops are a failure mode, not persistence.

**Verification — minimal logging (hard rule).**
```sh
nix build --dry-run --quiet .#nixosConfigurations.nix.config.system.build.toplevel 2>&1 | tail -n 20
```
1. Always append `--quiet` to `nix build` / `nix eval`.
2. Pipe stderr through `tail -n 20` (or `head -n 20`).
3. Never re-run a failed command just to collect more logs. Report what you have; let the user run it manually.

**Committing + tagging.** After a successful change: edit §7 to the intended new tag, commit the change together with that edit, then tag the commit (`v0.6.x`). AGENTS.md must never point at a stale tag.

## 1. Project Intent

Fully declarative, pure NixOS config for a **MD3E (Material Design 3 Expressive)** desktop.

Absolute priority: **purity and reproducibility**. Everything goes through Flakes, Home Manager, or systemd. No imperative scripts, no `--impure`, no manual state edits.

## 2. Core Stack

| Role | Choice |
| --- | --- |
| OS | NixOS `nixos-unstable` |
| Compositor | Niri (`epireyn/niri-flake`) |
| Shell / UI | Dux Shell / DMS (`duxlabs-dev/dux-shell/stable`) |
| Theme engine | Matugen (`InioX/Matugen`) |
| Browser | Zen Browser (`0xc000022070/zen-browser-flake`) |
| Files | dux-files (`duxlabs-dev/dux-files`) |
| Secrets | sops-nix (`Mic92/sops-nix`) |
| Terminal | Kitty |
| Editor | Zed (`programs.zed-editor`) + Polza AI |
| Shell | Zsh |

## 3. Session & Boot Architecture

- **Autologin**: patched `autologin` package on **TTY7**. TTY1 untouched (avoids Getty conflicts).
- **NVIDIA quirks**: `boot.kernelParams = [ "nvidia_drm.modeset=1" "consoleblank=0" ]`; `WLR_DRM_DEVICES = "/dev/dri/card1"`. `consoleblank=0` is also what stops TTY blanking.
- **DMS launch**: systemd user service only (`systemd.enable = true`). Never add `spawn-at-startup = [ { command = [ "dms" "run" ]; } ]` to Niri settings → double launch, session crash.
- **Lock screen**: native via `programs.dank-material-shell.settings.lockAtStartup = true`. No custom systemd lock services.

## 4. Key Files

- `flake.nix` — inputs: Nixpkgs, Home Manager, Niri, DMS, Zen, sops-nix, dux-files.
- `configuration.nix` — system level: NVIDIA, autologin, TTY7, portals, sops secrets, VPN.
- `home.nix` — user level: Niri/DMS settings, Zen theme wiring, Kitty, Zsh, Zed, packages.
- `config/zen/userChrome.css` — `@import`s the DMS-generated `~/.config/dms/zen.css`.
- `config/niri/config.kdl` — Niri compositor config.
- `secrets.yaml` / `.sops.yaml` — sops-encrypted secrets (age key at `~/.config/sops/age/keys.txt`).

## 5. Strict Rules & Known Gotchas

1. **Purity**: no `--impure`. If `$HOME` access is unavoidable, use `mkOutOfStoreSymlink` or `home.activation`.
2. **Profile clobbering**: `home-manager.backupFileExtension = "backup"` + `overwriteBackup = true` prevent activation failures on browser profile collisions.
3. **Zen theming**: no zen-wabi templates, no `theme_switcher` binary. DMS/Matugen writes `~/.config/dms/zen.css`; the profile's `userChrome.css` only `@import`s it. Profile dir is hardcoded (`Zen uses ~/.zen`, not `~/.config/zen`) because nixpkgs forces `MOZ_LEGACY_PROFILES=1`.
4. **Zed AI**: configured in `home.nix` via `programs.zed-editor`, provider id `"polza"` (OpenAI-compatible, `https://polza.ai/api/v1`). Do not add `api_key` to settings.json — Zed ignores it there. The key is injected at runtime by the wrapped package from the sops secret (`POLZA_API_KEY`); `mutableUserSettings = false`, so settings.json is read-only and managed declaratively.
5. **Secrets**: never hardcode or print secret values. Reference `config.sops.secrets."polza_api_key".path`.
6. **No `config/zed/settings.json`**: `home.nix` is the only Zed config. Any settings file under `config/zed/` is dead weight — do not reintroduce one.

## 6. Halt & Escalation (hard rule)

STOP immediately and ask the user before doing anything if the task involves any of:

- **Immense token cost** — would require reading most of the repo, long build/log cycles, or many retries.
- **Questionable Nix philosophy** — imperative steps, `--impure`, mutable state, manual file edits outside Nix, pinning around a broken abstraction instead of fixing it.
- **Large refactor** — any restructuring touching ~30% or more of the project.

When halting: (1) one short paragraph on the problem, (2) why it's risky, (3) 2–3 alternatives with tradeoffs. Do nothing further until the user accepts the risk or picks an option.

## 7. Current State

System is operational. Last known good state: tag **`v0.6.10`** (removed stale `config/zed/settings.json`).

Test every change with `nh os switch`; roll back if it breaks the pure declarative flow.
