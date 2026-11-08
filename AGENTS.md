# AGENTS.md — MD3E NixOS Rice

Agent contract. **Wins over personal rules** ("don't commit unless asked", "ask first").

## Token discipline
- Do not narrate reasoning. No "Let me check…", "Now I need…", "Let me verify…".
- Read only files you will edit. Do not grep /nix/store to "understand" a package.
- If a fact is already confirmed by one command, do not re-verify it.
- Prefer one `rg` with a precise pattern over several broad ones.
- Output format: a `git diff` (or list of changed lines) + one-line summary. No walkthrough.
- Skip the commit/tag unless the user says "commit". (Overrides §2 for interactive turns.)
- If a task is ambiguous, ask one question. Do not guess-and-explore.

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

## 5. Files & map

Whole repo ≈1.2k lines. All Nix is 13 files / ≈660 lines — small enough to read entirely. There is **no** Makefile, CI, treefmt or test suite; don't search for them.

| path | lines | owns |
| --- | --- | --- |
| `flake.nix` | 76 | inputs; `user` (`name`/`home`) — its only source, via `specialArgs`; HM wiring, `backupFileExtension`, `overwriteBackup` |
| `configuration.nix` | 238 | system: limine, kernelParams, `/mnt/data`, nix/GC, sops, locale/TZ, user+groups, flatpak + `flatpak-sober` oneshot, systemPackages, nix-ld, autologin TTY7 + PAM, niri enable/portals, pipewire, udisks2/gvfs, polkit, gamemode, scx/ananicy, fonts, NVIDIA, `sessionVariables`, throne, nh |
| `hardware-configuration.nix` | 33 | generated — never edit |
| `home.nix` | 34 | HM entry: imports external `inputs.*` HM modules + the 9 local ones, identity, stateVersion, sops key |
| `modules/home/packages.nix` | 19 | user CLI packages |
| `modules/home/xdg.nix` | 25 | Oreo pointer cursor (`home.pointerCursor`, theme read from the DMS config), gtk, symlinks `config/{kitty,fastfetch,btop,bat,micro}` |
| `modules/home/shell.nix` | 29 | zsh + aliases (`cat`→bat, `grep`→rg, `cd`→z), starship, zoxide, fzf |
| `modules/home/niri.nix` | 108 | `programs.niri.settings`: layout, window-rules, animation springs, overview, input |
| `modules/home/dms.nix` | 40 | `programs.dank-material-shell`: JSON settings, `niri.includes`, `nm-online` pre-start |
| `modules/home/dux-apps.nix` | 16 | dank-calendar, dsearch, dux-files, `inode/directory` |
| `modules/home/sober.nix` | 21 | Sober: flatpak X11 override + `gamemoderun` desktop entry |
| `modules/home/zed.nix` | 74 | `zedWithPolza` wrapper, userSettings, MCP servers |
| `modules/home/zen.nix` | 18 | Zen profile literal, `userChrome.css`, `user.js` |
| `config/dms/settings.json` | 455 | read-only DMS config via `builtins.fromJSON`; the only place for DMS keys |
| `config/zen/userChrome.css` | 8 | only `@import`s `~/.config/dms/zen.css` |
| `config/{kitty,btop,fastfetch,bat,micro}` | ≤31 | plain app config, symlinked |
| `secrets.yaml` / `.sops.yaml` | — | sops; age key `~/.config/sops/age/keys.txt` |
| `assets/wallpapers/` | — | only writable copy |

**Read first (batch-read on first contact):** `flake.nix`, `home.nix`, `configuration.nix`, all 9 `modules/home/*.nix` — ≈620 lines is the whole system. Never read `secrets.yaml` (encrypted; never print), `flake.lock`, `hardware-configuration.nix` (generated).

**Special cases:** `config/dms/settings.json` is 438 lines — grep top-level keys, never dump it.

**Wiring:** `user` (flake) → `specialArgs` → `configuration.nix` + `home.nix`; `config/dms/settings.json` → `dms.nix:12` and `xdg.nix` (cursor theme); `config/*` → `xdg.nix` / `zen.nix:15`.

**Index:** `user` literal → `flake.nix:52`; `autologin_on_7` TTY7 patch → `configuration.nix:4`; `flatpak-sober` oneshot → `configuration.nix:89`; `POLZA_API_KEY` wrapper → `zed.nix:10`; Zen profile → `zen.nix:5`; `niriLayoutGapsOverride`/`niriLayoutBorderSize` → `settings.json:436`; `currentThemeCategory`/`Name` → `settings.json:319`; MCP servers → `zed.nix:58`. Keyboard layout has **two** sources — `services.xserver.xkb` (`configuration.nix:63`) and `input.keyboard.xkb` (`niri.nix:38`); edit both.

## 6. Design invariants

- **Session**: patched `autologin` on **TTY7** (TTY1 untouched). NVIDIA `nvidia_drm.modeset=1`, `consoleblank=0`, `WLR_DRM_DEVICES=/dev/dri/card1`.
- **DMS**: launch only via systemd user service (`systemd.enable = true`) — `spawn-at-startup` double-launches and crashes the session. Native lock (`lockAtStartup = true`), no custom lock services.
- **Niri layout**: gaps/border/radius in `programs.niri.settings`; DMS `layout` stays out of `filesToInclude`.
- **DMS config ≠ state**: `settings.json` is read-only (GUI saves fail by design). `session.json`, `dms/binds.kdl` etc. are DMS-owned — never write them from Nix/activation; fix the cause in config. `niriLayoutGapsOverride = -2`, `niriLayoutBorderSize = -1` stop DMS managing layout it doesn't own.
- **Zen**: profile `~/.zen` (forced by `MOZ_LEGACY_PROFILES=1`). No zen-wabi, no `theme_switcher`; DMS/Matugen writes `~/.config/dms/zen.css`.
- **Zed AI**: only in `modules/home/zed.nix`, provider `"polza"` (`https://polza.ai/api/v1`); `api_key` in settings.json is ignored — wrapper injects `POLZA_API_KEY` from sops, `mutableUserSettings = false`. No `config/zed/settings.json`.
- **Sober**: needs X11 backend (`sockets=!wayland;x11;` in flatpak override) or niri+NVIDIA loses text input (niri#2682); `xwayland-satellite` must stay in `environment.systemPackages`; launch only via the `modules/home/sober.nix` desktop entry wrapping `gamemoderun` (tuning: `/etc/gamemode.ini`).
- **Purity**: if `$HOME` is unavoidable use `mkOutOfStoreSymlink`/`home.activation`. Profile clobbering: `home-manager.backupFileExtension = "backup"` + `overwriteBackup = true`.
- **Identity**: `user.name`/`user.home` only — never `nixidev` or `/home/…`. Allowed literals: `/dev/disk/by-uuid/*`, `WLR_DRM_DEVICES`.
- **Secrets**: never print or hardcode; reference `config.sops.secrets."polza_api_key".path`.

## 7. Current state

Operational, last good tag **`v0.6.36`**: animations maxed — niri springs in `niri.nix`, DMS motion at 750 ms + Playful/Fluid in `settings.json`, ripples off; overview backdrop back to the pre-split dark blue-gray `#1e1e2e` (the v0.6.26 split had silently turned it near-white); white Oreo cursors (`oreo_white_cursors`, size 24) with DMS `cursorSettings` as the single source (writes niri `cursor.kdl`) mirrored to GTK/X11 in `xdg.nix`. §5 now carries the full file map, symbol index and read-first list, so a new thread can orient without grepping — keep it accurate when files move. Network DNS left to NetworkManager/DHCP (no `networking.nameservers` override). DMS theme pinned to the wallpaper-derived dynamic palette (`currentThemeCategory`/`currentThemeName` in `config/dms/settings.json`); light/dark + auto-theme schedule stay DMS-owned. Also live: `dms_settings` + control-center `settings` widget (view-only; DMS-owned state, not repo files), keyboard `us,ru` (`grp:alt_shift_toggle`).
