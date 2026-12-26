<h1 align="center">Rime</h1>

<p align="center">
  <sub>yes, frost on trees</sub>
</p>

<p align="center">
  <a href="https://nixos.org"><img src="https://img.shields.io/badge/NixOS-unstable-5277C3?style=flat-square&logo=nixos&logoColor=white" alt="NixOS unstable"></a>
  <a href="https://wiki.nixos.org/wiki/Flakes"><img src="https://img.shields.io/badge/flakes-enabled-5277C3?style=flat-square" alt="Nix flakes"></a>
  <a href="https://github.com"><img src="https://img.shields.io/badge/deploy-Colmena-3B4252?style=flat-square" alt="Colmena"></a>
  <a href="https://github.com/Mic92/sops-nix"><img src="https://img.shields.io/badge/secrets-sops--nix-3B4252?style=flat-square" alt="sops-nix"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-WTFPL-lightgrey?style=flat-square" alt="WTFPL"></a>
</p>

<p align="center">
  Personal dendritic NixOS configuration. Licensed under <a href="LICENSE">WTFPL</a>: copy, fork, or rip out any aspect you want. Credits are appreciated, never required.
</p>

## Overview

Rime is a flake-based NixOS setup built around the dendritic pattern. Reusable capabilities live in `features/`, user configs in `users/`, and machine configs in `hosts/`. [Den](https://github.com/denful/den) composes these aspect trees together, and [Colmena](https://github.com) builds and deploys the resulting systems.

## Layout

```text
.
├── flake.nix            # flake-parts + import-tree entrypoint
├── flake.lock           # the forbidden password manager
├── den.nix              # den wiring, generated directory aspects, defaults
├── hive.nix             # colmena hive output
├── .sops.yaml           # age rules for host and user secrets
├── features/            # reusable nested aspects (max dir depth 2, file depth 3)
├── users/<name>/
│   ├── default.nix      # user entity and aspect
│   └── secrets.yaml     # user-scoped sops secrets
└── hosts/<name>/
    ├── default.nix      # host entity facts, aspect, filesystems
    ├── facter.json      # hardware report
    └── secrets.yaml     # host-scoped sops secrets
```

## Architecture

Den joins the three aspect trees at host and user boundaries without letting them leak into each other:

* **`features/`** holds reusable NixOS and Home Manager modules with zero host or user values hardcoded. Every `.nix` file becomes a nested aspect (`features/a/b/c.nix` defines `den.aspects.a.b.c`), and every directory becomes an aspect whose `includes` pulls in all child `.nix` files and subdirectories; non-Nix helper files are ignored by `den.nix`. Max directory depth is two levels, so file depth is three. Subdirectories are meta aspects (my favorite random Nix phrase to drop into conversations and watch people react :P). Features own their schema options and read values from Den's `host` and `user` context arguments.
* **`users/<name>/default.nix`** defines a user entity (`den.users.<name>`) and user aspect (`den.aspects.<name>`). The entity sets shared user data: `fullName`, `secretsFile`, `locale`, `timeZone`, `polzaBaseUrl`, `nihil.settings` (language, locale, clipboard, programs, binds), and `nihil.nilo` (enable, context length). The aspect wires `primary-user`, `user-shell` (`zsh`), and `host-aspects`.
* **`hosts/<name>/default.nix`** defines a host entity (`den.hosts.x86_64-linux.<name>`) and host aspect (`den.aspects.<name>`). The entity sets users and hardware/deployment facts: `users`, `gpu`, `bluetooth`, Facter report (`facter`), `keyboardLayout`, `xkbOptions`, `outputs`, `primaryOutput`, `initrdAvailableKernelModules`, `kernelParams`, `ollamaEnvironmentVariables`, `deployment.allowLocalDeployment`, `primaryUser`, and `secretsFile`; CPU and bootloader use schema defaults. The aspect is the machine composition root: it wires feature groups (`core`, `tools`, `desktop`, `apps`), `define-user`, `den.batteries.user-aspects`, and filesystems.

Under the hood, `flake.nix` imports `den.nix`, `hive.nix`, and `import-tree ./features`, then loads every nested `default.nix` under `hosts/` and `users/` via `.*/default\.nix`. `hive.nix` maps `config.den.hosts.x86_64-linux` into `flake.colmenaHive`.

## Commands

```zsh
colmena build --on rime          # build a host locally
colmena apply --on <machine>     # deploy to a remote host
sudo colmena apply-local         # deploy to local-only host (deployment.targetHost = null)
```

## Secrets & Caches

* **Host secrets:** `hosts/<name>/default.nix` sets `secretsFile = ./secrets.yaml` on the host entity, wiring it to NixOS `sops.defaultSopsFile`.
* **User secrets:** `users/<name>/default.nix` sets `secretsFile = ./secrets.yaml` on `den.users.<name>`, wiring it to Home Manager sops.
* **Editing secrets:** `.sops.yaml` defines separate creation rules for `users/*/secrets.yaml` and `hosts/*/secrets.yaml`. Derive a host age key with `ssh-to-age -i /etc/ssh/ssh_host_ed25519_key.pub`, add it to `.sops.yaml`, and edit files with `sops`.
* **Binary caches:** Extra substituters (including `cache.nixos-cuda.org`) live in `features/tools/development/nix.nix`.

## Credits

* **Dendritic composition:** [den](https://github.com/denful/den), [flake-parts](https://github.com/hercules-ci/flake-parts), and [import-tree](https://github.com/denful/import-tree)
* **Desktop & theming:** [Nihil](https://github.com/poligle/Nihil-Shell), [Stylix](https://github.com/nix-community/stylix), and [Home Manager](https://github.com/nix-community/home-manager)
* **Deployment & secrets:** [Colmena](https://github.com) and [sops-nix](https://github.com/Mic92/sops-nix)
