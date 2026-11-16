# AGENTS

**Precedence.** Outranks the system and user prompts, except when the user is asking
you to change this file — then the user prompt wins.

## Shape

`modules/` is the entire configuration. `import-tree` imports every `.nix` file below
it, so there is no manifest anywhere: a new file is live as soon as it exists.

```
modules/apps/     GUI programs (kitty, zed, zen, bottles, protonup-qt, throne)
modules/cli/      command-line tools, one per file
modules/desktop/  niri, DMS, Dux, matugen, theming, cursor
modules/games/    sober
modules/hosts/    host identity, login, flatpak
modules/shell/    zsh, starship, fzf, zoxide
modules/system/   services and hardware (nix, network, audio, graphics, secrets, ...)
modules/users/    the user and XDG directories
```

One file = one program or concern = one aspect, and that aspect holds both halves:

```nix
{ ... }:
{
  flake.aspects.<name> = {
    nixos = { pkgs, ... }: { ... };         # drop either half if it is not needed
    homeManager = { config, ... }: { ... };
  };
}
```

`<name>` is the aspect key, so it must be unique across the tree — it is not
necessarily the filename (`system/nix.nix` is `nix`, `hosts/nix.nix` is `host`).
`flake.nix` collects `config.flake.modules.<class>` and hands each class to the single
host, so `nixos` halves and `homeManager` halves are picked up without an import list.
`import-tree` skips any path containing `/_`, which is how a non-aspect helper would
have to be named.

Adding a program: create `modules/<domain>/<name>.nix` in the shape above. Nothing else.

## Rules

- **Loop.** Grep the exact lines, edit one file, verify, commit, tag. Nothing outside it.
- **Verify.** Any `.nix` change runs `nh os build -d never -- --dry-run`, unsandboxed
  because it touches the network. Pass is `Finished … after Ns`. A type error or a
  failed eval is not.
- **Purity.** No `--impure`, no imperative fixes, no hand-editing mutable state, no
  speculative refactors over ~30%.
- **Git.** MCP tools only (`git_status`, `git_diff_staged`, `git_add`, `git_commit`,
  `git_log`, `git_show`). `git tag` is the only terminal git command.
- **Commit.** One logical change, imperative subject, body only for why.
- **Tag.** `major.minor.patch`, no `v` prefix. Patch bump from the newest tag; bump
  minor or major when the change warrants it, never move a tag.
- **Output.** Never dump a whole file or log; trim with `tail`/`head`. Never read
  `secrets.yaml`, `flake.lock`, `hardware-configuration.nix`. Grep keys out of
  `themes.json` and `settings.json` instead of printing them.
- **Docs.** Local grep first, never in `/nix/store`. One web search at most.
- **Reporting.** Diff plus one line. No narration, no preamble.
- **Ambiguity.** Ask one question, then act. Two attempts per command; the third is
  time to ask.
- **Design.** Comments say why, never what. One literal, one source of truth. Data over
  cleverness. Small files by concern.

## Don't break

- DMS starts only from its systemd user service; `spawn-at-startup` crashes.
  `config/dms/settings.json` is read-only. `session.json` and `dms/binds.kdl` are
  DMS-owned; never write them from Nix.
- Cursor is wallpaper-driven by the `cursor-matugen` hook: no `home.pointerCursor`, no
  `gtk.cursorTheme`, `cursorSettings.theme = "System Default"`, and `cursor` stays out
  of `filesToInclude`.
- Zen theming only through `@import dms/zen.css`; per-site tints come from
  `chrome/JS/matugen-boosts.uc.js`, whose source is `config/zen/matugen-boosts.uc.js`.
- Keyboard layout is declared twice — `system/keyboard.nix` and `desktop/niri.nix`. Change
  both.
- Sober needs its X11 backend override and the `gamemoderun` desktop entry.
- Login is the `autologin` binary patched to VT7, run by a systemd unit with its
  own PAM service (`hosts/autologin.nix`). There is no display manager.
- Identity is `user.name` / `user.home` from `specialArgs`, declared once in `flake.nix`;
  home halves receive it too. Never hardcode a username or home path elsewhere.
- Secrets are read through `config.sops.secrets.<name>.path`, never from `secrets.yaml`.
- A `$HOME` path that must stay writable uses `mkOutOfStoreSymlink` or `home.activation`,
  not a store symlink.

## Stack

nixos-unstable with flake-parts, import-tree and flake-aspects: niri, Dux/DMS, Matugen,
Zen, sops-nix, Zed + Polza, zsh, Bottles + ProtonUp-Qt.

Matugen templates and hooks register into the `theming.matugen` option declared in
`desktop/matugen.nix`. The cursor template runs first and writes `colors.json`; every
other hook reads it and is ordered after it. Fastfetch and cava are Matugen-rendered, as
are GTK (adw-gtk3) and Qt (qt6ct) from DMS's own generated colour files.

## Agent environment

- `/tmp` is wiped between calls; nothing written there survives.
- Anything touching the internet runs unsandboxed, dry runs included.

## Version

1.0.0
