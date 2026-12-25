#!/usr/bin/env nix-shell
#!nix-shell -i bash -p jaq
# shellcheck shell=bash

set -euo pipefail

usage() {
  echo "usage: ${0##*/} [host]" >&2
  echo "checks NixOS options set in modules/ that match definitions from other modules" >&2
}

case "${1:-}" in
  -h | --help)
    usage
    exit 0
    ;;
esac

host="${1:-djungelskog}"
cd "$(dirname "$0")/.."

nix-instantiate --eval --strict --json --argstr host "$host" \
  --expr '{ host }: import ./scripts/redundant-options.nix (builtins.getAttr host (import ./.).nixosConfigurations)' \
  | jaq -r 'sort_by(.path)[] | "\(.path) = \(.value)\n  local: \(.local | join(", "))\n  upstream: \(.upstream | join(", "))"'
