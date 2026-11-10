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

Whole repo ≈1.8k lines. All Nix is 15 files / ≈870 lines — small enough to read entirely. There is **no** Makefile, CI, treefmt or test suite; don't search for them.

| path | lines | owns |
| --- | --- | --- |
| `flake.nix` | 76 | inputs; `user` (`name`/`home`) — its only source, via `specialArgs`; HM wiring, `backupFileExtension`, `overwriteBackup` |
| `configuration.nix` | 238 | system: limine, kernelParams, `/mnt/data`, nix/GC, sops, locale/TZ, user+groups, flatpak + `flatpak-sober` oneshot, systemPackages, nix-ld, autologin TTY7 + PAM, niri enable/portals, pipewire, udisks2/gvfs, polkit, gamemode, scx/ananicy, fonts, NVIDIA, `sessionVariables`, throne, nh |
| `hardware-configuration.nix` | 33 | generated — never edit |
| `home.nix` | 35 | HM entry: imports external `inputs.*` HM modules + the 10 local ones, identity, stateVersion, sops key |
| `modules/home/packages.nix` | 21 | user CLI packages (`jq`/`python3` are the cursor hook's runtime deps) |
| `modules/home/xdg.nix` | 12 | gtk, symlinks `config/{kitty,fastfetch,btop,bat,micro}` — never pins a cursor |
| `modules/home/shell.nix` | 29 | zsh + aliases (`cat`→bat, `grep`→rg, `cd`→z), starship, zoxide, fzf |
| `modules/home/niri.nix` | 110 | `programs.niri.settings`: layout, window-rules, animation springs, overview, input, `includes` |
| `modules/home/dms.nix` | 42 | `programs.dank-material-shell`: JSON settings, `niri.includes` (no `cursor`), `nm-online` pre-start |
| `modules/home/cursor.nix` | 135 | cursor: Material Bibata themes → `~/.icons` + `~/.local/share/icons`, `XCURSOR_SIZE`, activation seed for `cursor-theme.kdl`, Matugen `config.toml` + `cursor-matugen` hook |
| `modules/home/dux-apps.nix` | 16 | dank-calendar, dsearch, dux-files, `inode/directory` |
| `modules/home/sober.nix` | 21 | Sober: flatpak X11 override + `gamemoderun` desktop entry |
| `modules/home/zed.nix` | 74 | `zedWithPolza` wrapper, userSettings, MCP servers |
| `modules/home/zen.nix` | 18 | Zen profile literal, `userChrome.css`, `user.js` |
| `config/dms/settings.json` | 455 | read-only DMS config via `builtins.fromJSON`; the only place for DMS keys |
| `config/matugen/cursors.json` | 6 | Matugen template: generated primary → `color13`, plus `mode` |
| `config/matugen/themes.json` | 344 | vendored upstream palette list; drives both the matcher and the installed theme set |
| `pkgs/material-bibata-cursor.nix` | 80 | prebuilt v1.5.0 release tarballs → `share/icons` (Xcursor only) |
| `config/zen/userChrome.css` | 8 | only `@import`s `~/.config/dms/zen.css` |
| `config/{kitty,btop,fastfetch,bat,micro}` | ≤31 | plain app config, symlinked |
| `secrets.yaml` / `.sops.yaml` | — | sops; age key `~/.config/sops/age/keys.txt` |
| `assets/wallpapers/` | — | only writable copy |

**Read first (batch-read on first contact):** `flake.nix`, `home.nix`, `configuration.nix`, all 10 `modules/home/*.nix` — ≈730 lines is the whole system. Never read `secrets.yaml` (encrypted; never print), `flake.lock`, `hardware-configuration.nix` (generated). Never dump `config/matugen/themes.json` or `config/dms/settings.json`.

**Special cases:** `config/dms/settings.json` is 455 lines — grep top-level keys, never dump it.

**Wiring:** `user` (flake) → `specialArgs` → `configuration.nix` + `home.nix`; `config/dms/settings.json` → `dms.nix:12` and `cursor.nix:7` (cursor size → `XCURSOR_SIZE`); `config/matugen/*` → `cursor.nix`; `config/*` → `xdg.nix` / `zen.nix:15`.

**Index:** `user` literal → `flake.nix:52`; `autologin_on_7` TTY7 patch → `configuration.nix:4`; `flatpak-sober` oneshot → `configuration.nix:89`; `POLZA_API_KEY` wrapper → `zed.nix:10`; Zen profile → `zen.nix:5`; `niriLayoutGapsOverride`/`niriLayoutBorderSize` → `settings.json:436`; `currentThemeCategory`/`Name` → `settings.json:319`; MCP servers → `zed.nix:58`; cursor `includes` → `niri.nix:7`; upstream rev/hook → `cursor.nix:23`/`cursor.nix:31`; theme package → `pkgs/material-bibata-cursor.nix`. Keyboard layout has **two** sources — `services.xserver.xkb` (`configuration.nix:63`) and `input.keyboard.xkb` (`niri.nix:38`); edit both.

## 6. Design invariants

- **Session**: patched `autologin` on **TTY7** (TTY1 untouched). NVIDIA `nvidia_drm.modeset=1`, `consoleblank=0`, `WLR_DRM_DEVICES=/dev/dri/card1`.
- **DMS**: launch only via systemd user service (`systemd.enable = true`) — `spawn-at-startup` double-launches and crashes the session. Native lock (`lockAtStartup = true`), no custom lock services.
- **Niri layout**: gaps/border/radius in `programs.niri.settings`; DMS `layout` stays out of `filesToInclude`.
- **Cursor**: Matugen-owned (wallpaper-driven), never pinned by HM. `cursor.nix` classifies nothing itself: the DMS Matugen run merges our `[templates.cursor]`, the vendored `config/matugen/themes.json` maps `colors.primary` to a palette, and its hook writes niri's `~/.config/niri/cursor-theme.kdl` (included from the generated `hm.kdl` via `programs.niri.settings.includes`) + `niri msg action load-config-file`, the GTK gsettings theme, and `~/.icons/default/index.theme`. So: no `home.pointerCursor`/`gtk.cursorTheme` (a pinned `settings.ini` beats gsettings), `settings.json` `cursorSettings.theme` stays `System Default` and `cursor` stays out of `filesToInclude` (DMS would otherwise emit a stale `xcursor-theme`) — cursor **size** still comes from `settings.json` via `XCURSOR_SIZE`. `~/.icons` and `~/.local/share/icons` must stay writable dirs (never symlink them to the store); re-vendoring `themes.json` and bumping the pinned rev have to move together.
- **DMS config ≠ state**: `settings.json` is read-only (GUI saves fail by design). `session.json`, `dms/binds.kdl` etc. are DMS-owned — never write them from Nix/activation; fix the cause in config. `niriLayoutGapsOverride = -2`, `niriLayoutBorderSize = -1` stop DMS managing layout it doesn't own.
- **Zen**: profile `~/.zen` (forced by `MOZ_LEGACY_PROFILES=1`). No zen-wabi, no `theme_switcher`; DMS/Matugen writes `~/.config/dms/zen.css`.
- **Zed AI**: only in `modules/home/zed.nix`, provider `"polza"` (`https://polza.ai/api/v1`); `api_key` in settings.json is ignored — wrapper injects `POLZA_API_KEY` from sops, `mutableUserSettings = false`. No `config/zed/settings.json`.
- **Sober**: needs X11 backend (`sockets=!wayland;x11;` in flatpak override) or niri+NVIDIA loses text input (niri#2682); `xwayland-satellite` must stay in `environment.systemPackages`; launch only via the `modules/home/sober.nix` desktop entry wrapping `gamemoderun` (tuning: `/etc/gamemode.ini`).
- **Purity**: if `$HOME` is unavoidable use `mkOutOfStoreSymlink`/`home.activation`. Profile clobbering: `home-manager.backupFileExtension = "backup"` + `overwriteBackup = true`.
- **Identity**: `user.name`/`user.home` only — never `nixidev` or `/home/…`. Allowed literals: `/dev/disk/by-uuid/*`, `WLR_DRM_DEVICES`.
- **Secrets**: never print or hardcode; reference `config.sops.secrets."polza_api_key".path`.

## 7. Current state

Operational, last good tag **`v0.6.37`**: animations maxed — niri springs in `niri.nix`, DMS motion at 750 ms + Playful/Fluid in `settings.json`, `springBounce = 0`, ripples on; overview backdrop back to the pre-split dark blue-gray `#1e1e2e` (the v0.6.26 split had silently turned it near-white). Cursors are wallpaper-owned: the 57 prebuilt Material Bibata themes (`pkgs/material-bibata-cursor.nix`, linked into both Xcursor roots by `cursor.nix`) are matched to Matugen's primary by the `cursor-matugen` post-hook, which rewrites `~/.config/niri/cursor-theme.kdl` and asks niri to reload; GTK follows via gsettings, X11 via `~/.icons/default/index.theme`. DMS `cursorSettings` is `{ theme = "System Default", size = 24 }` and no longer drives niri. §5 now carries the full file map, symbol index and read-first list, so a new thread can orient without grepping — keep it accurate when files move. Network DNS left to NetworkManager/DHCP (no `networking.nameservers` override). DMS theme pinned to the wallpaper-derived dynamic palette (`currentThemeCategory`/`currentThemeName` in `config/dms/settings.json`); light/dark + auto-theme schedule stay DMS-owned. Also live: `dms_settings` + control-center `settings` widget (view-only; DMS-owned state, not repo files), keyboard `us,ru` (`grp:alt_shift_toggle`).
