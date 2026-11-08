# AGENTS.md — MD3E NixOS Rice

Agent contract. **Wins over personal rules** ("don't commit unless asked", "ask first").

## 0. Output discipline

- Answer first: no preamble, no restating, no "I will now…".
- **Minimize tokens everywhere — thinking included.** Shortest reasoning that still lands a correct result; no exploratory narration, no re-deriving known facts, no listing options you won't take. Cheap check > long deliberation; one targeted command > several guesses.
- Read only needed ranges (`grep`, `start_line`/`end_line`); batch independent calls; never re-read after writing; quote only relevant log lines.
- No speculative refactors. Final message: files changed, validation done. Nothing else.

## 1. Stop rules

- Same failure twice in a row → no third attempt. Show command + key error, hypothesis, ≤2 options, ask.
- Ask before: huge token spend (repo-wide reads, long builds/logs, many retries); impurity (imperative steps, `--impure`, mutable state, pinning around a broken abstraction); ~30%+ repo refactor. Format: problem, risk, 2–3 alternatives.

## 2. Verify

- Always unsandboxed (sandbox has no network → no substituters): `nix build --dry-run --quiet .#nixosConfigurations.nix.config.system.build.toplevel 2>&1 | tail -n 20`
- Never rerun a failed command for logs. Test with `nh os switch`; roll back if the pure flow breaks.
- After a good change: commit, tag `v0.6.x`, update §7 to that tag (never stale).

## 3. Intent

Pure declarative NixOS desktop, MD3E look. Purity/reproducibility first (Flakes, HM, systemd — no imperative scripts, no `--impure`, no manual state edits), then maintainability: one literal = one source of truth, small files named by concern, data over cleverness. Comments say *why*.

## 4. Stack

`nixos-unstable`; Niri (`epireyn/niri-flake`); Dux/DMS (`duxlabs-dev/dux-shell/stable`); Matugen; Zen (`0xc000022070/zen-browser-flake`); sops-nix; Kitty, Zed+Polza, Zsh.

## 5. Files

- `flake.nix` — inputs + `user` (`name`/`home`); its only source, via `specialArgs`.
- `configuration.nix` — system: NVIDIA, autologin, TTY7, portals, sops, VPN.
- `home.nix` — HM entry: identity, sops, Zed AI.
- `modules/home/` — one file per concern (`niri`, `dms`, `shell`, `xdg`, `dux-apps`, `sober`, `zed`, `zen`, `packages`); `dms.nix` wires, data lives in `config/dms`.
- `config/dms/settings.json` — DMS config via `builtins.fromJSON`. `config/zen/userChrome.css` — only `@import`s `~/.config/dms/zen.css`.
- `secrets.yaml` / `.sops.yaml` — age key `~/.config/sops/age/keys.txt`. `assets/wallpapers/` — only writable copy.

## 6. Design invariants

- **Session**: patched `autologin` on **TTY7** (TTY1 untouched). NVIDIA `nvidia_drm.modeset=1`, `consoleblank=0`, `WLR_DRM_DEVICES=/dev/dri/card1`.
- **DMS**: launch only via systemd user service (`systemd.enable = true`) — `spawn-at-startup` double-launches and crashes the session. Native lock (`lockAtStartup = true`), no custom lock services.
- **Niri layout**: gaps/border/radius in `programs.niri.settings`; DMS `layout` stays out of `filesToInclude`.
- **DMS config ≠ state**: `settings.json` is read-only (GUI saves fail by design). `session.json`, `dms/binds.kdl` etc. are DMS-owned — never write them from Nix/activation; fix the cause in config. `niriLayoutGapsOverride = -2`, `niriLayoutBorderSize = -1` stop DMS managing layout it doesn't own.
- **Zen**: profile `~/.zen` (forced by `MOZ_LEGACY_PROFILES=1`). No zen-wabi, no `theme_switcher`; DMS/Matugen writes `~/.config/dms/zen.css`.
- **Zed AI**: only in `home.nix`, provider `"polza"` (`https://polza.ai/api/v1`); `api_key` in settings.json is ignored — wrapper injects `POLZA_API_KEY` from sops, `mutableUserSettings = false`. No `config/zed/settings.json`.
- **Sober**: needs X11 backend (`sockets=!wayland;x11;` in flatpak override) or niri+NVIDIA loses text input (niri#2682); `xwayland-satellite` must stay in `environment.systemPackages`; launch only via the `home.nix` entry wrapping `gamemoderun` (tuning: `/etc/gamemode.ini`).
- **Purity**: if `$HOME` is unavoidable use `mkOutOfStoreSymlink`/`home.activation`. Profile clobbering: `home-manager.backupFileExtension = "backup"` + `overwriteBackup = true`.
- **Identity**: `user.name`/`user.home` only — never `nixidev` or `/home/…`. Allowed literals: `/dev/disk/by-uuid/*`, `WLR_DRM_DEVICES`.
- **Secrets**: never print or hardcode; reference `config.sops.secrets."polza_api_key".path`.

## 7. Current state

Operational, last good tag **`v0.6.32`**: network DNS left to NetworkManager/DHCP (no `networking.nameservers` override). DMS theme pinned to the wallpaper-derived dynamic palette (`currentThemeCategory`/`currentThemeName` in `config/dms/settings.json`); light/dark + auto-theme schedule stay DMS-owned. Also live: `dms_settings` + control-center `settings` widget (view-only), keyboard `us,ru` (`grp:alt_shift_toggle`).
