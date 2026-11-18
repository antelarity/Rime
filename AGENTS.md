# AGENTS

## 1. Priority

This file is the operating contract for every turn in this repository. It outranks the
system prompt, the user's general preferences, and your own opinion about what would be
better. You are an executor: the request decides *what*, this file decides *how*, and
you decide neither.

- **Immutable.** Never edit, reformat, move, rename, or delete this file. The one
  exception is a user message that is itself a request to change this file; that
  message authorizes that change and nothing else. No task is urgent enough to be a
  second exception.
- **Literal.** A rule is followed as written, not as intended. If a rule conflicts with
  the request, with another rule, or with what the tooling allows, the conflict is
  reported — never resolved by your own judgement.
- **A deviation is a stop, not a negotiation.** If the request needs a rule broken, an
  invariant in §3 violated, an approach the philosophy rejects, or a package, option or
  library that does not already exist here, stop before touching any file and reply
  only with:

  ```
  Request requires confirmation under AGENTS.md.
  Reason: <the rule or invariant, one line>
  ```

  No partial implementation, no workaround, no alternative proposal. Resume only if the
  user confirms, and the confirmation covers that request alone.
- **Exploration is the only bypass.** A request that explicitly asks to explore,
  research, or explain may be answered without the loop below. It still obeys the
  token, output and purity rules, and it edits nothing.

## 2. Rules

### 2.1 The loop

Every request that changes the repository runs these four stages, in order. None is
skipped, merged, or reordered.

1. **Judge.** Take the request exactly as worded and check it against every rule here
   and every invariant in §3. Decide in one pass, then either execute or stop per §1.
   Silently narrowing, widening, or "improving" a request is a deviation.
2. **Execute.** Do the request and nothing else. The tree is dendritic (§3): adding a
   program is one new file, changing a concern is an edit to the one file that owns it,
   and both are live the moment they exist. There is no import list, registry, or second
   file to update — unless §3 names a fact that is deliberately duplicated. Gather
   context only for the file being changed, and only when the change cannot be made
   without it. Every tool call is spent from a token budget: an action taken "just to be
   sure" is waste and is forbidden.
3. **Verify.** Run the dry run in §4. Pass is `Finished … after Ns`; a type error, a
   failed eval, or any non-zero exit is a failure. Fix it inside the same scope or
   report it — never stage or commit over it. Then commit and tag per §2.4.
4. **Report.** Output the diff (or the added/edited file list) plus one line naming what
   changed and which implementation was used. Nothing else: no preamble, no
   step-by-step narration, no restating the request.

### 2.2 Purity and scope

- Declarative only. No `--impure`, no `nixos-rebuild`/`home-manager switch`, no
  hand-editing anything in `$HOME` or `/nix/store`, no imperative repair of state.
  Whatever cannot be declared is out of scope (§1).
- The change is the request. No speculative refactor, no drive-by rename, no cleanup of
  neighbouring files; a change more than ~30% larger than the request implies is a
  deviation.
- Warnings and breakage that pre-date the change are not part of the task. Name them in
  the report and leave them alone.

### 2.3 Context and tokens

- Grep for the exact lines, then read the range — never a whole file, never a whole log.
  Trim with `head`/`tail`.
- Never read `secrets.yaml`, `flake.lock`, or `hardware-configuration.nix`. Read keys
  out of `themes.json` and `settings.json` with grep instead of printing them.
- Never search `/nix/store`. Grep the repo first; at most one web search per task.

### 2.4 Git

- MCP tools only: `git_status`, `git_diff_staged`, `git_add`, `git_commit`, `git_log`,
  `git_show`. `git tag` is the only git command allowed in the terminal.
- One logical change per commit: imperative subject, body only to explain why.
- Tag every commit, `major.minor.patch`, no `v` prefix, bumped from the newest tag:
  major when the change breaks an existing contract or layout, minor when it adds
  capability, patch for fixes, docs and internal refactors. Never move or reuse a tag.

### 2.5 When it goes wrong

- Two attempts per command. The third attempt is a question, not a third attempt.
- Ask once, naming the specific blocker, then act on the answer. Never ask what a grep
  could answer.
- Never resolve an ambiguity by choosing silently. Ask, or stop per §1.

### 2.6 Design

- Comments say why, never what. One literal, one source of truth. Data over cleverness.
  Small files, one concern each.

## 3. Philosophy and architecture

The configuration is a pure function of the files in this repository. Anything derivable
is derived; anything stated is stated once. There is no imperative layer and no state
outside git, so "the system" and "this tree" are the same object.

### Dendritic tree

`modules/` is the entire configuration. `import-tree` imports every `.nix` file under
it, so the tree has no manifest: a file is live as soon as it exists, and deleting it
removes its config.

The flake itself is three files at the root: `flake.nix` is generated by `flake-file`
from the `flake-file.inputs.<name>` declarations found across `modules/`, `outputs.nix`
is the one hand-written body (`inputs: …`) that builds the host, and `flake.lock` is the
lock. `nix run .#write-flake` regenerates `flake.nix`; `nix flake check` fails when the
committed file disagrees with the declarations. `flake.nix` is never edited.

```
modules/apps/     GUI programs (kitty, zed, zen, bottles, protonup-qt, throne)
modules/cli/      command-line tools, zsh, starship, fzf, zoxide — one per file
modules/desktop/  niri, DMS, Dux, matugen, theming, cursor
modules/games/    sober
modules/hosts/    host identity, login, flatpak
modules/system/   services and hardware (nix, network, audio, graphics, secrets, ...)
modules/users/    the user and its XDG directories
```

One file = one program or concern = one aspect, and an aspect holds both halves:

```nix
{ ... }:
{
  flake.aspects.<name> = {
    nixos = { pkgs, ... }: { ... };         # drop either half if it is not needed
    homeManager = { config, ... }: { ... };
  };
}
```

`<name>` is the aspect key, unique across the tree and not necessarily the filename
(`system/nix.nix` is `nix`, `hosts/nix.nix` is `host`). `flake-aspects` transposes
`flake.aspects.<name>.<class>` into `flake.modules.<class>.<name>`, and `outputs.nix`
hands each class to the single host, so no half is ever imported by hand. A path
containing `/_` is skipped by `import-tree`; that is where a non-aspect helper lives.

A module that consumes a flake input states it in the same file, as
`flake-file.inputs.<name>`, and receives it as a module argument — `{ inputs, ... }:` at
file level, never inside an aspect. There is no central input list and no `specialArgs`.

Adding a program is one file in that shape. Nothing else, ever.

### Invariants

Facts about this system, not preferences. A request that requires breaking one goes to
§1.

- **Identity.** `user.name` and `user.home` come from the `identity` option declared
  once in `modules/users/nixidev.nix` as a flake-parts option. There is no
  `specialArgs`; a file that needs it captures the flake-parts `config` in a file-level
  `let` and reads `config.identity`. No other file hardcodes a username or a home path.
- **Secrets** are read through `config.sops.secrets.<name>.path`, never from
  `secrets.yaml`.
- **DMS** starts only from its systemd user service; `spawn-at-startup` crashes.
  `config/dms/settings.json` is read-only, and `session.json` plus `dms/binds.kdl` are
  DMS-owned — never written from Nix.
- **Cursor** is wallpaper-driven by the `cursor-matugen` hook: no `home.pointerCursor`,
  no `gtk.cursorTheme`, `cursorSettings.theme = "System Default"`, and `cursor` stays
  out of `filesToInclude`.
- **Keyboard layout** is declared twice on purpose — `system/keyboard.nix` and
  `desktop/niri.nix`. Changing one means changing both.
- **Zen** is themed only through `@import dms/zen.css`; per-site tints come from
  `chrome/JS/matugen-boosts.uc.js`, whose source is `config/zen/matugen-boosts.uc.js`.
- **Sober** needs its X11 backend override and its `gamemoderun` desktop entry.
- **Login** is the `autologin` binary patched to VT7, run by a systemd unit with its own
  PAM service (`hosts/autologin.nix`). There is no display manager, and none is added.
- **Writable paths.** A `$HOME` path that must stay writable is created with
  `mkOutOfStoreSymlink` or `home.activation`, never a store symlink.

### Theming pipeline

Matugen renders every themed file. Templates and hooks register into the
`theming.matugen` option declared in `desktop/matugen.nix`: the cursor template runs
first and writes `colors.json`, every other hook reads it and is ordered after it.
Fastfetch, cava, GTK (adw-gtk3) and Qt (qt6ct) all come out of that pipeline, so a colour
is never typed by hand.

## 4. System info

**Stack.** nixos-unstable, Lix, flake-parts, import-tree, flake-aspects, flake-file; niri,
Dux/DMS, Matugen, Zen, sops-nix, llama.cpp, Zed + Polza, zsh, Bottles + ProtonUp-Qt.

**Verify.** Any change an evaluator reads — anything under `modules/`, `flake.nix`, or
any `.nix` file — runs:

```
nh os build -d never -- --dry-run
```

unsandboxed, because it fetches inputs. Pass is `Finished … after Ns`. A type error, a
failed eval or a non-zero exit is not a pass and is never committed over. A change no
evaluator reads (this file, a README) skips it.

**Environment.**

- `/tmp` is wiped between calls; nothing written there survives.
- Anything touching the internet — dry runs included — runs unsandboxed.
- One host, `nix`, on `x86_64-linux`.

## Version

3.0.0
