<h1 align="center">Rime</h1>

<p align="center">
  <sub>yes, frost on trees</sub>
</p>

<p align="center">
  <a href="https://nixos.org"><img src="https://img.shields.io/badge/NixOS-unstable-5277C3?style=flat-square&logo=nixos&logoColor=white" alt="NixOS unstable"></a>
  <a href="https://wiki.nixos.org/wiki/Flakes"><img src="https://img.shields.io/badge/flakes-enabled-5277C3?style=flat-square" alt="Nix flakes"></a>
  <a href="https://github.com/zhaofengli/colmena"><img src="https://img.shields.io/badge/deploy-Colmena-3B4252?style=flat-square" alt="Colmena"></a>
  <a href="https://github.com/Mic92/sops-nix"><img src="https://img.shields.io/badge/secrets-sops--nix-3B4252?style=flat-square" alt="sops-nix"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-WTFPL-lightgrey?style=flat-square" alt="WTFPL"></a>
</p>

This is my personal NixOS config. It is flake-based and dendritic: `features/`, `users/`, and `hosts/` aspects get composed through Den, then Colmena builds and deploys hosts.

## Architecture

Den joins the aspect trees at host and user boundaries:

* **`features/`:** Reusable NixOS and Home Manager capabilities, with no host- or user-specific values. Files become nested aspects (`features/a/b/c.nix` defines `den.aspects.a.b.c`), and every directory is an aspect too: its generated `includes` pulls in all child files and subdirectories. Max directory depth is two levels, so file depth is three. Subdirectories are meta aspects. Btw that is my favorite random nix phrase to drop into random conversations and watch people react :P Features own their host or user schema options and read them from the Den `host` and `user` context arguments.
* **`users/<name>/default.nix`:** User entity (`den.users.<name>`) plus named user aspect (`den.aspects.<name>`). The entity holds shared user settings (full name, locale, timezone, `secretsFile`, Nihil settings, Polza URL). The aspect wires `define-user`, `primary-user`, `user-shell`, `host-aspects`, and user features. User-scoped secrets live in `users/<name>/secrets.yaml`.
* **`hosts/<name>/default.nix`:** Host entity (`den.hosts.x86_64-linux.<name>`) plus host aspect (`den.aspects.<name>`). The entity lists users and declares host facts (GPU, CPU, Bluetooth, bootloader, Facter report, keyboard layouts, displays, kernel params, deployment, `primaryUser`, `secretsFile`). The aspect includes feature groups plus `den.batteries.user-aspects` and adds file systems.

`flake.nix` imports `den.nix`, `hive.nix`, and `import-tree ./features`, then loads only `hosts/*/default.nix` and `users/*/default.nix`. `hive.nix` turns `config.den.hosts.x86_64-linux` into `flake.colmenaHive` using each host's `mainModule`. `den.nix` generates directory aspects and sets global defaults. `features/core/user-profile.nix` applies the primary user's locale, timezone, Polza URL, and account descriptions, while `features/core/security/secrets.nix` declares host and user `secretsFile` options and wires sops-nix when they are present. Determinate Nix is included through its flake input but disabled in `features/tools/development/nix.nix` because its download hosts are unreachable from this network.

## Layout

```text
.
├── den.nix              # Den wiring, generated directory aspects, defaults
├── hive.nix             # Colmena hive output
├── users/<name>/
│   ├── default.nix      # User entity and aspect
│   └── secrets.yaml     # User-scoped SOPS secrets
├── hosts/<name>/
│   ├── default.nix      # Host entity facts, aspect, filesystems
│   ├── facter.json      # Hardware report
│   └── secrets.yaml     # Host-scoped SOPS secrets
├── features/            # Reusable nested aspects (max dir depth 2, file depth 3)
├── flake.nix            # flake-parts + import-tree entrypoint
├── flake.lock           # The forbidden password manager
└── .sops.yaml           # Age rules for host and user secrets
```

## Commands

```zsh
colmena build --on rime                        # Build a host locally
colmena apply --on <machine>                   # Deploy to a remote host
sudo colmena apply-local                       # Deploy to local-only host (deployment.targetHost = null)
```

## Secrets & Caches

* **Host secrets:** `hosts/<name>/default.nix` sets `secretsFile = ./secrets.yaml` on the host entity. It becomes the NixOS `sops.defaultSopsFile`. Host services read values like `mtproto_ws_proxy_secret` for `tg-ws-proxy`.
* **User secrets:** `users/<name>/default.nix` sets `secretsFile = ./secrets.yaml` on `den.users.<name>`. Home Manager sops uses it for values like `ai_api_key` and `vpn_subscription_url`.
* **Editing:** `.sops.yaml` has separate creation rules for `users/*/secrets.yaml` and `hosts/*/secrets.yaml`, both using the admin age key. Derive the age key with `ssh-to-age -i /etc/ssh/ssh_host_ed25519_key.pub`, add it to `.sops.yaml`, and edit either file with `sops`.
* **Caches:** Extra binary caches (including `cache.nixos-cuda.org`) live in `features/tools/development/nix.nix`.

## Credits

* **Den & dendritic composition:** [den](https://github.com/denful/den), [flake-parts](https://github.com/hercules-ci/flake-parts), and [import-tree](https://github.com/denful/import-tree).
* **Desktop & theming:** [Nihil](https://github.com/poligle/Nihil-Shell), [Stylix](https://github.com/nix-community/stylix), and [Home Manager](https://github.com/nix-community/home-manager).
* **Deployment & secrets:** [Colmena](https://github.com/zhaofengli/colmena) and [sops-nix](https://github.com/Mic92/sops-nix).
