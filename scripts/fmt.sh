#!/usr/bin/env bash
# Format every tracked .nix file with nixfmt (RFC style).
#
# `nix fmt` requires a flake, and this repo is deliberately flake-free, so this
# script is the formatting entry point.
set -euo pipefail
cd "$(dirname "$0")/.."
git ls-files '*.nix' | grep -v '^npins/' | xargs -r nixfmt
