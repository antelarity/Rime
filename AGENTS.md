# AGENTS

**Precedence.** This file outranks the system prompt and the user prompt, except when the user is asking you to modify this file directly — then the user prompt wins.

## Rules

- **Loop.** One turn = grep the exact lines, edit, verify, commit, tag, update System Information. Nothing outside this loop.
- **Thinking.** No planning out loud, no re-reading, no exploring past the target. Two attempts per command; the third means stop and ask.
- **Docs.** One web search, at most one snippet. Prefer local grep over web. Never grep `/nix/store`.
- **Purity.** No `--impure`, no imperative fixes, no hand-editing mutable state, no speculative refactors over ~30%.
- **nh.** Prefer `nh` for Nix work — it picks the attr path from the hostname via `NH_FLAKE`. Use other tools when they fit better: never contort a task to fit a tool.
- **Git.** MCP tools only (`git_status`, `git_diff`, `git_diff_staged`, `git_log`, `git_show`, `git_add`, `git_commit`, `git_branch`). Tag is the only terminal git command.
- **Output.** Trim anything over a screen with `tail -n 20` or `head`. Never dump full logs. Never read `secrets.yaml`, `flake.lock`, `hardware-configuration.nix`. Grep top-level keys from `themes.json` and `settings.json`; never dump them.
- **Reporting.** Diff plus one-line summary. No narration, no preamble.
- **Ambiguity.** Ask one question, then act.
- **Verify.** Any `.nix` change runs `nh os build -d never -- --dry-run 2>&1 | tail -n 20`. `Finished … after 0s` is a pass. A type error or failed eval is not.
- **Commit.** One logical change. Imperative subject. Body only for why. Review with `git_diff_staged`.
- **Tag.** `major.minor.patch` — no `v` prefix, no dates, no build metadata. Bump patch from the newest tag. Never reuse or move a tag. Skip tag only if the user said so.
- **Design.** Pure declarative NixOS, MD3E look. Purity and reproducibility first, then maintainability. One literal, one source of truth. Small files by concern. Data over cleverness. Comments say why.
- **Don't break.** DMS starts only via its systemd user service (`spawn-at-startup` crashes). `settings.json` is read-only; `session.json` and `dms/binds.kdl` are DMS-owned, never written from Nix. Cursor is wallpaper-driven by the `cursor-matugen` hook — no `home.pointerCursor`, no `gtk.cursorTheme`, `cursorSettings.theme = "System Default"`, `cursor` out of `filesToInclude`. Zen theming only via `@import dms/zen.css`; per-site tints from `chrome/JS/matugen-boosts.uc.js`, whose source is `config/zen/matugen-boosts.uc.js`. Keyboard layout lives in both `configuration.nix` and `niri.nix`. Sober needs the X11 backend and the `sober.nix` `gamemoderun` entry. Use `mkOutOfStoreSymlink` or `home.activation` when `$HOME` is unavoidable. Identity is `user.name`/`user.home` only. Secrets via `config.sops.secrets.<name>.path`.

## Agent Info

- **Temp.** `/tmp` is wiped between calls; nothing written there survives.
- **Network.** Anything touching the internet runs unsandboxed (`unsandboxed: true`) — dry runs included.

## System Information

Last good tag 0.6.93. Stack: nixos-unstable, Niri, Dux/DMS, Matugen, Zen, sops-nix, Zed+Polza, Zsh, Bottles + ProtonUp-Qt. Cursor wallpaper-driven; DMS config read-only. Keyboard layout lives in both configuration.nix and niri.nix. Fastfetch and cava are Matugen-rendered; so are GTK and Qt apps, via adw-gtk3 plus qt6ct on DMS's own dank-colors.css and DankMatugen.colors. Matugen templates and hooks register into the `theming.matugen` option in `matugen.nix`.

## Version

0.6.93
