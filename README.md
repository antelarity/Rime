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

* **`features/`:** Reusable NixOS and Home Manager capabilities, with no host- or user-specific values. Files become nested aspects (`features/a/b/c.nix` defines `den.aspects.a.b.c`), and every directory is an aspect too: its generated `includes` pulls in all child files and subdirectories. Max directory depth is two levels, so file depth is three. Subdirectories are meta aspects. Btw that is my favorite random nix phrase to drop into random conversations and watch people react :P
* **`users/<name>/default.nix`:** Named user aspect (`den.aspects.<name>`). It wires the user batteries (`define-user`, `primary-user`, `user-shell`, `host-aspects`), sets `nixos.userSpecs.<name>` (locale, timezone, home, `secretsFile`, Nihil settings, Polza URL), and keeps user-scoped secrets in `users/<name>/secrets.yaml`.
* **`hosts/<name>/default.nix`:** Host aspect (`den.aspects.<name>`) and host membership (`den.hosts.x86_64-linux.<name>.users.<user> = { };`). It includes feature groups plus `den.batteries.user-aspects`, sets typed `hostSpec` values (GPU, CPU, Bluetooth, bootloader, Facter report, displays, kernel params, deployment target, etc.), file systems, and the host-scoped `secretsFile = ./secrets.yaml`.

`flake.nix` imports `den.nix`, `hive.nix`, and `import-tree ./features`, then loads only `hosts/*/default.nix` and `users/*/default.nix`. `hive.nix` turns `config.den.hosts.x86_64-linux` into `flake.colmenaHive` using each host's `mainModule`. Two feature aspects project the typed specs into modules: `features/core/user-spec.nix` maps `userSpecs` into NixOS and Home Manager, while `features/core/security/secrets.nix` wires sops-nix for both host and user secrets. Determinate Nix is included through its flake input but disabled in `features/tools/development/nix.nix` because its download hosts are unreachable from this network.

## Layout

```text
.
├── den.nix              # Den wiring, generated directory aspects, host/user schemas
├── hive.nix             # Colmena hive output
├── users/<name>/
│   ├── default.nix      # User aspect and userSpecs
│   └── secrets.yaml     # User-scoped SOPS secrets
├── hosts/<name>/
│   ├── default.nix      # Host aspect, hostSpec, filesystems, secretsFile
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
sudo colmena apply-local                       # Deploy to local-only host (targetHost = null)
```

## Secrets & Caches

* **Host secrets:** `hosts/<name>/secrets.yaml` is set as `secretsFile` on the host aspect and becomes the NixOS `sops.defaultSopsFile`. Host services read values like `mtproto_ws_proxy_secret` for `tg-ws-proxy`.
* **User secrets:** `users/<name>/secrets.yaml` is set as `userSpecs.<name>.secretsFile`. sops-nix exposes it in both NixOS and Home Manager for values like `ai_api_key` and `vpn_subscription_url`.
* **Editing:** `.sops.yaml` has separate creation rules for `users/*/secrets.yaml` and `hosts/*/secrets.yaml`, both using the admin age key. Derive the age key with `ssh-to-age -i /etc/ssh/ssh_host_ed25519_key.pub`, add it to `.sops.yaml`, and edit either file with `sops`.
* **Caches:** Extra binary caches (including `cache.nixos-cuda.org`) live in `features/tools/development/nix.nix`.

## Credits

* **Den & dendritic composition:** [den](https://github.com/denful/den), [flake-parts](https://github.com/hercules-ci/flake-parts), and [import-tree](https://github.com/denful/import-tree).
* **Desktop & theming:** [Nihil](https://github.com/poligle/Nihil-Shell), [Stylix](https://github.com/nix-community/stylix), and [Home Manager](https://github.com/nix-community/home-manager).
* **Deployment & secrets:** [Colmena](https://github.com/zhaofengli/colmena) and [sops-nix](https://github.com/Mic92/sops-nix).
