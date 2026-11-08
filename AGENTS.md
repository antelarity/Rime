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

Second priority: **human maintainability of the architecture**. A human must be able to read, audit and change this config without reverse-engineering it. Concretely:
- One source of truth per fact — never duplicate a literal (user name, home path, profile name, secret path).
- Small, focused files with names that state what they configure; no god-file growth.
- Plain data and direct option assignment over clever indirection; no abstraction layers, code generation, or helper DSLs a human cannot trace by reading.
- Comments explain *why* (constraints, quirks, upstream bugs), never *what*.
- If a change makes the config harder to follow, it is wrong even if it evaluates.

## 2. Core Stack

| Role | Choice |
| --- | --- |
| OS | NixOS `nixos-unstable` |
| Compositor | Niri (`epireyn/niri-flake`) |
| Shell / UI | Dux Shell / DMS (`duxlabs-dev/dux-shell/stable`) |
| Theme engine | Matugen (`InioX/Matugen`) |
| Browser | Zen Browser (`0xc000022070/zen-browser-flake`) |
| Files | dux-files (`duxlabs-dev/dux-files`) |
| Calendar | dux-calendar (`duxlabs-dev/dux-calendar`) |
| Search | dux-search (`duxlabs-dev/dux-search`) |
| Secrets | sops-nix (`Mic92/sops-nix`) |
| Terminal | Kitty |
| Editor | Zed (`programs.zed-editor`) + Polza AI |
| Shell | Zsh |

## 3. Session & Boot Architecture

- **Autologin**: patched `autologin` package on **TTY7**. TTY1 untouched (avoids Getty conflicts).
- **NVIDIA quirks**: `boot.kernelParams = [ "nvidia_drm.modeset=1" "consoleblank=0" ]`; `WLR_DRM_DEVICES = "/dev/dri/card1"`. `consoleblank=0` is also what stops TTY blanking.
- **DMS launch**: systemd user service only (`systemd.enable = true`). Never add `spawn-at-startup = [ { command = [ "dms" "run" ]; } ]` to Niri settings → double launch, session crash.
- **Lock screen**: native via `programs.dank-material-shell.settings.lockAtStartup = true`. No custom systemd lock services.
- **Niri layout ownership**: gaps, border, focus-ring and window corner radius live in `programs.niri.settings`. The DMS `layout` include is deliberately absent — DMS still writes `~/.config/niri/dms/layout.kdl`, but nothing includes it. Never re-add `"layout"` to `filesToInclude`.

## 4. Key Files

- `flake.nix` — inputs: Nixpkgs, Home Manager, Niri, DMS, Zen, sops-nix, dux-files. Also holds `user` (`name` + `home`), the single source of truth for the account identity, passed to modules via `specialArgs` / `home-manager.extraSpecialArgs`.
- `configuration.nix` — system level: NVIDIA, autologin, TTY7, portals, sops secrets, VPN.
- `home.nix` — home-manager entry: imports the flake's home modules plus `modules/home/*.nix`; holds identity and sops.
- `modules/home/` — user level, one file per concern: `niri.nix`, `dms.nix` (wiring, session seed and activation; DMS data stays in `config/dms`), `shell.nix`, `xdg.nix`, `dux-apps.nix`, `sober.nix`, `zed.nix`, `zen.nix`, `packages.nix`.
- `config/zen/userChrome.css` — `@import`s the DMS-generated `~/.config/dms/zen.css`.

- `secrets.yaml` / `.sops.yaml` — sops-encrypted secrets (age key at `~/.config/sops/age/keys.txt`).
- `config/dms/settings.json` — config: read via `builtins.fromJSON`, linked read-only from the store.
- `config/dms/session.seed.json` — pure state seed (wallpapers, weather, lock positions, launcher history). `home.nix` merges in `wallpaperCyclingFolderPath` (derived from `assets/wallpapers`) before seeding. `home.activation.dmsSessionSeed` copies it once when `~/.local/state/dms/session.json` is missing or still a store symlink; after that DMS owns the file.
- `assets/wallpapers/` — the shell's wallpaper folder (`wallpaperCyclingFolderPath`). It must stay the writable checkout path, not a store copy: `home.nix` derives it from `home.homeDirectory` and `home.activation.dmsWallpaperDir` pins it in the live `session.json`.

## 5. Strict Rules & Known Gotchas

1. **Purity**: no `--impure`. If `$HOME` access is unavoidable, use `mkOutOfStoreSymlink` or `home.activation`.
2. **Profile clobbering**: `home-manager.backupFileExtension = "backup"` + `overwriteBackup = true` prevent activation failures on browser profile collisions.
3. **Zen theming**: no zen-wabi templates, no `theme_switcher` binary. DMS/Matugen writes `~/.config/dms/zen.css`; the profile's `userChrome.css` only `@import`s it. Profile dir is hardcoded (`Zen uses ~/.zen`, not `~/.config/zen`) because nixpkgs forces `MOZ_LEGACY_PROFILES=1`.
4. **Zed AI**: configured in `home.nix` via `programs.zed-editor`, provider id `"polza"` (OpenAI-compatible, `https://polza.ai/api/v1`). Do not add `api_key` to settings.json — Zed ignores it there. The key is injected at runtime by the wrapped package from the sops secret (`POLZA_API_KEY`); `mutableUserSettings = false`, so settings.json is read-only and managed declaratively.
5. **Secrets**: never hardcode or print secret values. Reference `config.sops.secrets."polza_api_key".path`.
6. **No `config/zed/settings.json`**: `home.nix` is the only Zed config. Any settings file under `config/zed/` is dead weight — do not reintroduce one.
7. **Paths & identity**: username and home directory exist only as `user.name` / `user.home` in `flake.nix`. Never re-hardcode `nixidev` or `/home/...`; use `user.name` / `user.home` (or `config.home.homeDirectory` inside `home.nix`). The only permitted path literals are hardware facts: `/dev/disk/by-uuid/*` in `hardware-configuration.yaml` and `WLR_DRM_DEVICES`.
8. **DMS state split**: `settings.json` is read-only (edit `config/dms/settings.json`, never the GUI); its saves fail by design. `session.json` is runtime state and must stay writable: never set `programs.dank-material-shell.session` (that would link it read-only and kill hot swapping), only the one-shot seed in `home.activation.dmsSessionSeed`. `niriLayoutGapsOverride = -2` and `niriLayoutBorderSize = -1` keep DMS from managing layout values it no longer owns. Exception: `wallpaperCyclingFolderPath` is config, so `home.activation.dmsWallpaperDir` rewrites that one key of the live `session.json` when it drifts (the settings GUI is disabled).
9. **Settings GUI is disabled**: `builtInPluginSettings.dms_settings_search.enabled = false` and `builtInPluginSettings.dms_settings.enabled = false` (the latter is the `ipc:settings` core app that the launcher surfaces as a "Settings" entry), the control-center `settings` widget is `enabled: false`, and `home.activation.dmsDropSettingsBind` strips the `Mod+Comma` block from the runtime-generated `dms/binds.kdl`. Do not re-enable any of them; config changes go through the repo JSON.
10. **Sober input**: Sober runs its X11 backend. `home.nix` pins `sockets=!wayland;x11;` at `~/.local/share/flatpak/overrides/org.vinegarhq.Sober`; without it niri+NVIDIA gets no text-box input (niri#2682, sober#1671), and `SOBER_FORCE_NEW_TEXT_RENDERER=1` did not help. `xwayland-satellite` must stay in `environment.systemPackages` — niri 26.04 has no built-in Xwayland, and without it Sober exits with no display.
11. **Sober + GameMode**: launch only via the `org.vinegarhq.Sober` desktop entry in `home.nix`; it shadows flatpak's exported entry (same desktop id) with `gamemoderun flatpak run …`. `gamemoderun` registers from the host flatpak process, which stays alive for the session; the sandbox strips `LD_PRELOAD`. `programs.gamemode` tuning lives in `/etc/gamemode.ini`; per-user `gamemode.ini` is treated as unsafe and skips `[gpu]`.

## 6. Halt & Escalation (hard rule)

STOP immediately and ask the user before doing anything if the task involves any of:

- **Immense token cost** — would require reading most of the repo, long build/log cycles, or many retries.
- **Questionable Nix philosophy** — imperative steps, `--impure`, mutable state, manual file edits outside Nix, pinning around a broken abstraction instead of fixing it.
- **Large refactor** — any restructuring touching ~30% or more of the project.

When halting: (1) one short paragraph on the problem, (2) why it's risky, (3) 2–3 alternatives with tradeoffs. Do nothing further until the user accepts the risk or picks an option.

## 7. Current State

System is operational. Last known good state: tag **`v0.6.26`** (home config split into one file per concern under `modules/home/`, DMS data still in `config/dms`; wallpaper folder pinned to the repo's `assets/wallpapers` via `wallpaperCyclingFolderPath`; Sober on its X11 backend via a declarative flatpak override because the Wayland client has no text input under niri+NVIDIA; launched through `gamemoderun` via a desktop entry that shadows flatpak's; GameMode set to performance governor, screensaver inhibit, softrealtime and renice -5. `xwayland-satellite` installed for niri; keyboard layout `us,ru` with `grp:alt_shift_toggle`; DNS pinned to Quad9 + Cloudflare with NetworkManager `dns = "none"`).

Test every change with `nh os switch`; roll back if it breaks the pure declarative flow.
