#!/usr/bin/env nix-shell
#!nix-shell -i bash -p coreutils findutils gawk jaq tree-sitter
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

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

grammar=$(nix build --no-link --print-out-paths --impure --expr '(import (import ./.tack).nixpkgs { system = builtins.currentSystem; }).tree-sitter-grammars.tree-sitter-nix')
cat >"$tmp/query.scm" <<'EOF'
(binding
  attrpath: (attrpath) @path
  expression: (_) @value)
EOF

find modules -name '*.nix' -print0 \
  | xargs -0 -r tree-sitter query -l "$grammar/parser" --lang-name nix -c "$tmp/query.scm" 2>/dev/null \
  | awk -F'`' '/capture: 0 - path/ { print $2 }' \
  | grep -E '^[a-zA-Z_][a-zA-Z0-9_.-]*\.[a-zA-Z0-9_.-]+$' \
  | sort -u \
  | jaq -R -s 'split("\n") | map(select(length > 0) | split("."))' >"$tmp/paths.json"

nix eval --impure --json \
  --expr "import ./scripts/redundant-options.nix { host = \"$host\"; pathsFile = \"$tmp/paths.json\"; }" \
  | jaq -r 'sort_by(.path)[] | "\(.path) = \(.value)\n  local: \(.local | join(", "))\n  upstream: \(.upstream | join(", "))"'
