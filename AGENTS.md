# AGENTS.md

Rules for AI coding agents. Read fully before acting.

## Repo

Flake-free dendritic NixOS hub: `modules/` (reusable aspects) + `hosts/` (machines), joined only at a host's `includes`. Stack: Den, npins, with-inputs, Colmena, Rayfish. `nix` = Lix.

- **Add an aspect:** create `modules/<area>/<name>.nix` defining `den.aspects.<name>`; declare its inputs inside it. Helper files prefixed with `_` are skipped by import-tree.
- **Add a host:** copy the simplest existing `hosts/<name>/default.nix`, add a `nixos-facter` report (`facter.json`), done.

## Repo map

- `modules/apps` — Zed, Zen.
- `modules/desktop` — niri/dux/DMS shell and theming.
- `modules/development` — git, Android, Python, Nix tooling.
- `modules/gaming` — Bottles, ProtonUp-Qt, Sober.
- `modules/host` — autologin, flatpak, home-manager.
- `modules/network` — Rayfish mesh, proxy suite, Zapret, Bore.
- `modules/security` — auth, sops secrets (per-host path via `secretsFile`).
- `modules/shell` — interactive shell: zsh, fzf, starship, zoxide.
- `modules/system` — base tweaks, audio, `services/llama-cpp`.
- `modules/terminal` — terminal emulator & editor: kitty, micro.
- `modules/tools` — standalone CLI utilities, one file per program (bat, btop, eza, jq, …).
- `modules/user` — identity and XDG dirs.
- `hosts/<name>` — one machine; `default.nix` selects aspects.

## Cross-aspect contracts

A few seams are shared on purpose; keep them explicit instead of adding new hardcoded paths or names.

- **Palette:** `theming.matugen.paletteFile` (default `${xdg.configHome}/colors.json`) is the single palette file: the `cursor` template writes it (`colors.color13` is the primary, `mode` the brightness) and `icons`/`fastfetch` read it. `theming.matugen.hookTemplate` orders them after the writer. Take the option, don't rebuild the path.
- **Icons:** consumers read the stable `theming.iconTheme.name`; the recolor hook repoints links inside the overlay, never the name.
- **Cursor:** although it lives in `desktop/theme`, the cursor aspect writes `niri/cursor-theme.kdl` and reads `shell.cursorSize` — it is niri/shell-specific, not shell-agnostic.
- **llama.cpp:** unit names live in `modules/system/services/_llama-cpp-units.nix`; the service aspect and the Zed wrapper (which starts/stops them) both import it. Rename there only.

## Gate

    colmena build -f hive.nix

Builds all hosts locally. Must end with `All done!`. Apply via `colmena apply -f hive.nix --on <machine>` over the Rayfish mesh.

Local-only hosts (`deployment.targetHost = null`, e.g. `aspecthub`) are applied with `colmena apply-local -f hive.nix` — `colmena apply` skips them and reports `All done!` without doing anything.

Fast loop: `colmena build -f hive.nix --on <machine>` scopes evaluation to one
host. Parse-only: `nix-instantiate --parse <file>`. `./scripts/check.sh` (also
run by `.githooks/pre-commit`) covers changed files in seconds.

## Hard rules

1. **Never create `flake.nix` or `flake.lock`** — their presence forces Colmena's flake mode; their absence is what makes `hive.nix` work.
2. **Never hand-edit `npins/sources.json` or `facter.json`** — regenerate (`nix-shell . -A flake-file.sh --run write-npins`, `nixos-facter`). Manual overrides go in the host aspect.
3. **Aspect inputs live in the consuming file** (`flake-file.inputs.<name>`). Framework inputs (`nixpkgs`, `den`, `import-tree`, `flake-file`, `with-inputs`) only in `modules/den.nix`. No central input registry.
4. **Hosts register by existing** (`hosts/<name>/default.nix`). Never list them in `hive.nix` or `modules/den.nix`.
5. **Host-specific config** (host/user names, `deployment.*`, hardware) never lives in `modules/`.
6. **No general Nix helpers** (`nh`, etc.). Colmena is the interface.
7. **Never commit** unless explicitly instructed.
8. **Never use `sudo`.** Root work goes through `pkexec <command>`; polkit prompts
   the operator for the password. A detached shell must never block on an
   interactive `sudo` password prompt.

## Known deviations (do not "fix")

- `npins/inputs.nix` injects `rev`/`shortRev` and a fixed `lastModifiedDate` for `niri-stable` (npins resolves it to an annotated tag, but `niri-flake` keys stable versions by the underlying commit). Removing breaks eval.
- `aspecthub` sets `deployment.targetHost = null` — apply it with `colmena apply-local -f hive.nix` (not `colmena apply`). Bootstrap only.

## Running in the background

The agent usually works detached and is rarely watched, so it must make itself
heard:

- **Notify constantly.** After anything worth seeing — a command that needs the
  operator's confirmation and was not auto-accepted, a failure, a decision only
  the operator can make, a long build finishing — send a desktop notification:

      notify-send "AspectHub agent" "<one line about what happened>"

  `notify-send` comes from `modules/tools/libnotify.nix` and is rendered by the
  DMS notification daemon. Spam is fine; it is how the operator follows along.
  If the command cannot find the session bus, prefix it with
  `DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/<uid>/bus`, where `<uid>` is the
  operator's `id -u`.
- **Root via `pkexec`, never `sudo`.** For anything that needs root, run
  `pkexec <command>` and let the operator authenticate the polkit prompt by
  hand. `sudo` is banned (hard rule 8): it would block a detached shell on a
  password prompt that no one sees.

## Working style

- **Isolation is the goal.** Dendritic is explicit, narrow seams between aspects, not just auto-import. Every coupling you make explicit (or remove) is +social credit for the agent; a new hidden shared path or name is social-credit debt and a review flag.
- Edit first, build second. Repo is git-tracked; wrong edits are cheap.
- Read ≤3 files, only what the task needs. Search with `command grep -nE` instead of reading whole files. Don't open `modules/den.nix`, `hive.nix`, `default.nix`, or `npins/inputs.nix` "for context."
- Trust the handoff — don't re-read to confirm it. Don't re-run the build if your edits didn't affect evaluation.
- Missing path → ask the operator; don't explore.
- One log line per action. Minimal diffs. Don't echo the handoff or duplicate command output.
