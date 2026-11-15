# AGENTS.md — MD3E NixOS Rice

## 0. The only rule

**You are an executor, not a reasoner. Act, then verify. Do not think about acting.**

Every turn follows one loop and nothing else:

1. `rg`/`grep` the exact lines you need (one precise pattern).
2. Edit those lines.
3. `nh os build -- --dry-run` if `.nix` changed.
4. Commit + tag (git MCP), update §7.

If a step isn't 1–4, do not do it.

## 1. Bans (violating these is task failure, even if code works)

**Overthinking — banned.**
- No planning out loud. No "let me consider". No weighing options you will not take.
- No re-reading a file after writing it. No re-confirming a fact one command already proved.
- No exploring beyond the target file + lines. No "understanding" the repo first.
- Simple task = direct edit. If it feels like it needs thought, it's still a direct edit.
- Two attempts max on any command. Third attempt is banned — stop, report, ask.

**Doc dumping — banned.**
- No `raw`, no full HTML, no whole docs pages, ever. No "fetch to be safe".
- Web: one search, then at most one snippet. If the snippet answers it, stop.
- Local/installed/repo → `grep`/`find_path`, never web.
- Never grep `/nix/store`. Never look for Makefile/CI/tests/treefmt — none exist.

**Purity — banned.**
- No `--impure`, no imperative fixes, no hand-editing mutable state.
- No speculative refactors, no ~30%+ refactors without asking.

**Raw Nix — not required.**
- Prefer `nh` where it does the job: `nh os build`, `nh os switch`, `nh search`, `nh clean`. `programs.nh.flake` exports `NH_FLAKE`, and `nh` picks `nixosConfigurations.nix` from the hostname — no attr path, no `-f flake.nix`.
- Any other command is allowed when it is the right tool (`nix eval`, `nix flake check`, `nixos-rebuild ... --dry-run`, `nix-store`, `rg`). Never contort a task to fit `nh`.
- Git goes through the git MCP tools, never shell `git`: `git_status`, `git_diff`/`git_diff_staged`, `git_log`, `git_show`, `git_add` + `git_commit`, `git_branch`. Only `git tag` (and push) has no MCP equivalent, so those stay terminal commands.

**Full output — banned.**
- Every command that can print more than a screenful (builds, evals, logs) must be trimmed: `... 2>&1 | tail -n 20` (or `head_lines`/`tail_lines`). Never dump a whole log "to be safe". Logs/history come from `git_log`/`git_show` (with `max_count`), not `git log`.
- Failure needs the failing lines only, not the preceding 500.

**Reading — banned.**
- Never read/print `secrets.yaml`, `flake.lock`, `hardware-configuration.nix`.
- Never dump `config/matugen/themes.json` or `config/dms/settings.json` (455 lines; grep top-level keys only).
- Never write DMS-owned files (`session.json`, `dms/binds.kdl`) from Nix/activation.

**Output — banned.**
- No narration, no preamble, no restating, no walkthroughs.
- Output = diff + one-line summary. That's it.

Ambiguous task → ask exactly one question, then act on the answer. Never guess-and-explore.

## 2. Verify → commit → tag (run after every change, no asking)

1. If any `.nix` changed (unsandboxed — sandbox has no network):
   `nh os build -d never -- --dry-run 2>&1 | tail -n 20`
   "Finished … after 0s" is a pass; a type error or a failed evaluation is not.
2. Commit now via git MCP — `git_add` the intended files, then `git_commit`. One logical change. Imperative subject (`cursor: seed theme before DMS start`), body only for *why*. Review with `git_status`/`git_diff_staged` instead of shell `git status`/`git diff`.
3. Tag `v0.6.x` — the one git step without an MCP tool, so terminal: bump patch from the newest tag (`git --no-pager tag --list 'v0.6.*' --sort=-v:refname | head -n 1`, unsandboxed for the tag write). Never reuse or move a tag.
4. Update §7 **Current state**. Never leave it stale.
5. Skip tag/push only if the user said so.

## 3. Intent

Pure declarative NixOS desktop, MD3E look. Purity/reproducibility first (Flakes, HM, systemd — no imperative scripts, no `--impure`, no manual state edits), then maintainability: one literal = one source of truth, small files named by concern, data over cleverness. Comments say *why*.

## 4. Stack

`nixos-unstable`; Niri (`epireyn/niri-flake`); Dux/DMS (`duxlabs-dev/dux-shell/stable`); Matugen; Zen (`0xc000022070/zen-browser-flake`); sops-nix; Kitty, Zed+Polza, Zsh.

## 5. Files

≈1040 lines of Nix — batch-read `flake.nix`, `home.nix`, `configuration.nix`, `modules/home/*.nix` on first contact.

| path | owns |
| --- | --- |
| `flake.nix` | inputs; `user` (`name`/`home`, only source, via `specialArgs`); HM wiring, `backupFileExtension`, `overwriteBackup` |
| `configuration.nix` | system: limine, kernelParams, `/mnt/data`, nix/GC, sops, locale/TZ, user+groups, flatpak + `flatpak-sober` oneshot, systemPackages, nix-ld, autologin TTY7 + PAM, niri enable/portals, pipewire, udisks2/gvfs, polkit, gamemode, scx/ananicy, fonts, NVIDIA, `sessionVariables`, throne, nh |
| `hardware-configuration.nix` | generated — never edit |
| `home.nix` | HM entry: external `inputs.*` HM modules + the 10 local ones, identity, stateVersion, sops key |
| `modules/home/kitty.nix` | kitty only (system package, so `package = null`); everything CLI lives in `modules/home/cli/` |
| `modules/home/cli/*.nix` | one file per CLI tool, aggregated by `cli/default.nix`: adb (`android-tools`), `pipes`, `globe-cli`, `unimatrix`, `nms`, `cava`, `terminal-rain-lightning` (packaged from GitHub), `fd`/`file`/`unzip`/`zip`/`wget`, plus the moved `programs.{bat,btop,micro}`, `fastfetch` (with its inline Matugen template + logo), the hook deps (`jq`/`python3`/`imagemagick`), `eza`, `ripgrep`, `git`, `nvd`, `nix-output-monitor`, `nixd`, `pamixer`, `wireplumber`, `wl-clipboard`, `cliphist` |
| `modules/home/xdg.nix` | gtk + `nixos-icons` + `xdg.userDirs` (`$XDG_PICTURES_DIR`) — never pins a cursor |
| `modules/home/shell.nix` | zsh + aliases (`cat`→bat, `grep`→rg, `cd`→z), starship, zoxide, fzf |
| `modules/home/niri.nix` | `programs.niri.settings`: layout, window-rules, animation springs, overview, input, `includes` |
| `modules/home/dms.nix` | `programs.dank-material-shell`: JSON settings, `niri.includes` (no `cursor`), `nm-online` pre-start |
| `modules/home/cursor.nix` | Material Bibata themes → `~/.icons` + `~/.local/share/icons`, `XCURSOR_SIZE`, activation seed for `cursor-theme.kdl`, inline Matugen template + `config.toml` (the single file DMS reads, so it also registers the fastfetch template from `cli/fastfetch.nix`) + `cursor-matugen` hook |
| `modules/home/dux-apps.nix` | dank-calendar, dsearch, dux-files, `inode/directory` |
| `modules/home/sober.nix` | Sober: flatpak X11 override + `gamemoderun` desktop entry |
| `modules/home/zed.nix` | `zedWithPolza` wrapper, userSettings, MCP servers |
| `modules/home/zen.nix` | `programs.zen-browser` + `patchedZen` (fx-autoconfig `mozilla.cfg` next to `lib/zen-bin-*`), `matugen-boosts.uc.js` (Boost bridge), `userChrome.css`/`userContent.css` (import `dms/zen.css`), `user.js`, activation profile linking |
| `config/dms/settings.json` | read-only DMS config via `builtins.fromJSON`; the only place for DMS keys |
| `config/matugen/themes.json` | vendored upstream palette list; drives both the matcher and the installed theme set |
| `pkgs/material-bibata-cursor.nix` | prebuilt v1.5.0 release tarballs → `share/icons` (Xcursor only) |
| `secrets.yaml` / `.sops.yaml` | sops; age key `~/.config/sops/age/keys.txt` |
| `assets/wallpapers/` | only writable copy |

## 6. Design invariants

- **Session**: patched `autologin` on **TTY7** (TTY1 untouched). NVIDIA `nvidia_drm.modeset=1`, `consoleblank=0`, `WLR_DRM_DEVICES=/dev/dri/card1`.
- **DMS**: launch only via systemd user service (`systemd.enable = true`) — `spawn-at-startup` double-launches and crashes the session. Native lock (`lockAtStartup = true`), no custom lock services.
- **Niri layout**: gaps/border/radius in `programs.niri.settings`; DMS `layout` stays out of `filesToInclude`. `niriLayoutGapsOverride = -2`, `niriLayoutBorderSize = -1` stop DMS managing layout it doesn't own.
- **DMS config ≠ state**: `settings.json` is read-only (GUI saves fail by design). `session.json`, `dms/binds.kdl` etc. are DMS-owned — never write them from Nix/activation; fix the cause in config.
- **Cursor**: Matugen-owned (wallpaper-driven), never pinned by HM. The DMS Matugen run merges `[templates.cursor]`, `config/matugen/themes.json` maps `colors.primary` to a palette, and the `cursor-matugen` hook writes `~/.config/niri/cursor-theme.kdl` (pulled in via `programs.niri.settings.includes`) + `niri msg action load-config-file`, the GTK gsettings theme, and `~/.icons/default/index.theme`. Therefore: no `home.pointerCursor`/`gtk.cursorTheme` (a pinned `settings.ini` beats gsettings); `cursorSettings.theme` stays `System Default` and `cursor` stays out of `filesToInclude` (DMS would emit a stale `xcursor-theme`); size still comes from `settings.json` via `XCURSOR_SIZE`. `~/.icons` and `~/.local/share/icons` stay writable dirs (never symlink to the store); re-vendoring `themes.json` and bumping the pinned rev move together.
- **Zen**: profile `~/.zen` (forced by `MOZ_LEGACY_PROFILES=1`). Theming stays DMS-only: `chrome/userChrome.css` and `chrome/userContent.css` do nothing but `@import url("file://$XDG_CONFIG_HOME/dms/zen.css")` (plus new-tab background and a Matugen `::selection`), so never duplicate a colour here and never wrap/override the import (wabi wrappers broke page rendering). Per-site tinting is Zen's own Boosts, written by `chrome/JS/matugen-boosts.uc.js`: it reads `colors.json` `.colors.color13`, converts to HSL, assigns `boostData` (`dotAngleDeg = h`, `saturation = 1 - s`, `brightness = clamp01((l - 0.1) / 0.9)`, `secondaryDotAngleDegDelta = 55` except light mode) per http(s) host and persists with `saveBoostToStore` — no custom CSS, no actors. The same script re-parses the imported `dms/zen.css` sheet into every open chrome window whenever its text changes, so the sidebar/toolbars repaint on a wallpaper change instead of needing a restart. Updates are event-driven, not polled: the script binds a unix socket (`~/.cache/matugen-boosts-zen.sock`, 0600, stale file unlinked first) and the `cursor-matugen` Matugen post-hook sends one byte to it after every run, so the hook is a no-op when Zen is closed. The timer exists only as a fallback for the case where the bind fails. It must not run before the manager's async store read (`zen-boosts-update`) or it would persist an empty map and drop existing boosts, and it must use the chrome-global `Services` (importing `resource://gre/modules/Services.sys.mjs` throws and kills the whole script). fx-autoconfig is required to load it, so `patchedZen` copies the zen package and drops `mozilla.cfg` + `defaults/pref/config-prefs.js` beside `lib/zen-bin-*`; `chrome/utils` is symlinked from the pinned source. `home.activation.zenProfiles` reads `~/.zen/profiles.ini` (Zen-owned, read-only) plus any `~/.zen/*/` holding `prefs.js`, links the two sheets, the script and a `user.js` with `toolkit.legacyUserProfileCustomizations.stylesheets`, and deletes the old wabi `chrome/JS/Matugen` + `matugen-bridge.uc.js` — no profile path is hardcoded, since Zen salts the directory name per install (`<salt>.Default Profile`). `home.activation.reloadMatugen` restarts `dms.service` so DMS re-runs Matugen right after `nh os switch` (a missing unit must not fail activation).
- **Zed AI**: only in `modules/home/zed.nix`, provider `"polza"` (`https://polza.ai/api/v1`); `api_key` in settings.json is ignored — the wrapper injects `POLZA_API_KEY` from sops, `mutableUserSettings = false`. No `config/zed/settings.json`.
- **Sober**: needs the X11 backend (`sockets=!wayland;x11;`) or niri+NVIDIA loses text input (niri#2682); `xwayland-satellite` stays in `environment.systemPackages`; launch only via the `sober.nix` desktop entry wrapping `gamemoderun` (tuning: `/etc/gamemode.ini`).
- **Keyboard layout has two sources** — `services.xserver.xkb` (`configuration.nix`) and `input.keyboard.xkb` (`niri.nix`). Edit both.
- **Purity**: if `$HOME` is unavoidable use `mkOutOfStoreSymlink`/`home.activation`. Profile clobbering: `home-manager.backupFileExtension = "backup"` + `overwriteBackup = true`.
- **Identity**: `user.name`/`user.home` only — never `nixidev` or `/home/…`. Allowed literals: `/dev/disk/by-uuid/*`, `WLR_DRM_DEVICES`.
- **Secrets**: never print or hardcode; reference `config.sops.secrets."polza_api_key".path`.

## 7. Current state

Operational, last good tag **`v0.6.84`**: all user config is declarative — every CLI tool is its own file under `modules/home/cli/` (aggregated by `cli/default.nix`), so `modules/home/kitty.nix` is kitty only and `nixos-icons` sits with gtk in `modules/home/xdg.nix`; `config/` holds only `dms/settings.json` and `matugen/themes.json`. cava now has a Matugen template (5-stop gradient in the wallpaper's primary family, rendered to `~/.config/cava/config`); the other fun CLI tools (unimatrix, nms, pipes, globe) already inherit the wallpaper palette through kitty's DMS-rendered `dank-theme.conf`,  fastfetch's logo is a vendored webp pinned to upstream commit `d796b23` at `~/.config/fastfetch/images/nixos-logo.webp` (HM file); the hook recolours it with `magick -colorspace gray -fill <primary> -tint 100 -modulate 100,150` into `nixos-colored.png` next to it (`PRIMARY` comes from `colors.json`'s `.colors.color13`, which Matugen writes synchronously — the fastfetch config is still stale while the hook runs; falls back to `#cba6f7`), which is what `logo.type = "kitty"` renders (`kitty-direct` is PNG-only, logo `height = 13`); its whole config is Matugen-rendered to `~/.config/fastfetch/config.jsonc` by the template registered in `cursor.nix`'s `matugen/config.toml`, so colours come from `primary`/`on_surface`/`outline` (hex, which fastfetch turns into 24-bit SGR) and are not HM files. The module list is `3x break` → `title` (`keyWidth = 10`) → 11 icon-keyed modules (os/kernel/packages/shell/terminal/wm/cursor/terminalfont/uptime/datetime/media) → `2x break`; glyphs are JSON `\uXXXX` escapes so the source stays ASCII. Zen keeps DMS theming (`userChrome.css`/`userContent.css` only `@import` `dms/zen.css`), but per-site tints now come from Zen Boosts: `chrome/JS/matugen-boosts.uc.js`, loaded by a package-patched fx-autoconfig (`mozilla.cfg` + `defaults/pref/config-prefs.js` beside `lib/zen-bin-*`, `chrome/utils` symlinked from the pin), reads `colors.json`'s `.colors.color13`, converts it to HSL and `saveBoostToStore`s `dotAngleDeg`/`saturation`/`brightness` for every http(s) host; the sweep runs from `TabSelect`/`TabOpen` plus a unix-socket event, not a poll, because `TabOpen` fires before the page has a `currentURI` and restored tabs are lazy (`hostOf` was null for every tab, so nothing was ever tinted until later sweeps). `matugen-boosts.uc.js` binds `~/.cache/matugen-boosts-zen.sock` (`nsIFile` + `initWithFilename`, 0600, stale path unlinked first — the API rejects a plain string) with `asyncListen`; each accepted connection triggers one `syncAll()` 500 ms later, because `colors.json` and `zen.css` are separate Matugen outputs and the hook can fire before the sheet lands. `cursor.nix`'s `cursor-matugen` post-hook sends one byte with `nc -U` after every Matugen run and does nothing when the socket is absent, so a closed browser costs nothing; the 2 s timer remains only as a fallback if the bind fails. It waits for `zen-boosts-update` (the manager's async store read) before writing, so existing boosts are never clobbered, and logs to `~/.cache/matugen-boosts.log` since chrome-context failures are otherwise silent. The same socket event also re-parses the imported `dms/zen.css` sheet (`InspectorUtils.parseStyleSheet`) when its text changes, so the browser chrome (sidebar, toolbars) repaints on a wallpaper change instead of waiting for a restart; `userChrome.css` keeps the `@import` for first paint, and the read is a string (IOUtils is async — awaiting it matters). The socket is closed and unlinked on `quit-application-granted`; the sandbox blocks `bind()` on AF_UNIX, so only an unsandboxed run can test it. `home.activation.zenProfiles` links it — and removes the wabi `chrome/JS/Matugen` + `matugen-bridge.uc.js` — into the profiles discovered from `~/.zen/profiles.ini` (every `Path=`, relative to `~/.zen` unless absolute) and every `~/.zen/*/` holding `prefs.js`/`times.json`, with `user.js` setting `toolkit.legacyUserProfileCustomizations.stylesheets`; the profile directory is never hardcoded because Zen salts the name per install (`<salt>.Default Profile`), it is deduped, and a system with no profile yet only warns. `home.activation.reloadMatugen` restarts `dms.service` so DMS re-runs Matugen right after `nh os switch`. Web-page selection is Matugen-coloured by `userContent.css` (`::selection` = `--zen-primary-color`, text via `contrast-color()` with the bg fallback). `cursor.nix` is back to the color13-only Matugen template (no Zen palette roles, no `matugen-vars.json`). Animations maxed (niri springs, DMS motion 750 ms + Playful/Fluid, `springBounce = 0`, ripples on, overview backdrop `#1e1e2e`). Cursors are wallpaper-owned: 57 prebuilt Material Bibata themes matched to Matugen's primary. DMS theme pinned to the wallpaper-derived dynamic palette (`currentThemeCategory`/`currentThemeName`); light/dark + auto-theme schedule stay DMS-owned. DNS left to NetworkManager/DHCP (no `networking.nameservers`). XDG user dirs are managed in `modules/home/xdg.nix`, so `user-dirs.dirs` exists and `$XDG_PICTURES_DIR` = `~/Pictures` — DMS builds its screenshot path as `<PicturesLocation>/Screenshots` (`NiriService.qml`), which now lands in `~/Pictures/Screenshots` instead of failing on an empty location. Live but DMS-owned, not repo files: `dms_settings`, control-center `settings` widget. Keyboard `us,ru` (`grp:alt_shift_toggle`). Zed's `available_models` carries three Polza entries — `deepseek-v4.1-flash` (also `agent.default_model`, thinking `effort = "low"`), `deepseek-v4-pro` and `deepseek-v4-flash` — so the variants can be A/B'd from the model picker; `v4-pro` is text-only and rejects image attachments. Build checks go through `nh` (`nh os build -d never -- --dry-run`) — `programs.nh.flake` exports `NH_FLAKE`, so nh takes `nixosConfigurations.nix` from the hostname and the raw `nix build …#nixosConfigurations.nix…` attr path is no longer used. Git work runs through the MCP tools (`git_status`/`git_diff_staged`/`git_log`/`git_show`/`git_add`/`git_commit`/`git_branch`); only tagging and pushing stay terminal because no MCP tool covers them.
