# notflake

flake-free nixos configs with `tack` and `den`. everything under `modules/` is auto-imported via `import-tree` (see [notes/STRUCTURE.md](notes/STRUCTURE.md)).

## nixos

build for the current host and activate. use `boot` instead of `switch` to activate on the next boot.

```sh
rom build "nixosConfigurations.$(hostname -s).config.system.build.toplevel" -- -f . \
  && nixos-rebuild switch --elevate=run0 --store-path ./result
```

for a build only, run the `rom build` command on its own.

## packages & formatting

```sh
# local package example
rom build packages.x86_64-linux.caddy-desec -- -f .
rom run -f . packages.x86_64-linux.caddy-desec -- version

# format & lint (nixfmt, deadnix, statix, ruff, shellcheck)
rom run --impure -f . formatter.x86_64-linux
rom run --impure -f . formatter.x86_64-linux -- --ci

# formatting and package tests
rom build checks.x86_64-linux -- -f . --no-link
```

<details>
<summary>legacy <code>nix-build</code> commands</summary>

```bash
set -o pipefail
nix-build -A packages.x86_64-linux.caddy-desec --log-format internal-json 2>&1 | rom
nix-build -A formatter.x86_64-linux --log-format internal-json 2>&1 | rom && ./result/bin/treefmt --ci
nix-build -A checks.x86_64-linux.formatting --log-format internal-json 2>&1 | rom
```

</details>

## tack

pins live in `.tack/pins.toml` and lock to `.tack/pins.lock.json`.

| task | command |
| --- | --- |
| update all / group / pin | `tack update`, `tack update core`, `tack update nixpkgs home-manager` |
| check upstream drift & PRs | `tack look` |
| add or remove a PR patch | `tack patch add\|rm <pin> <pr-url>` |
| refresh patches | `tack patch update [pin ...]` |
| dedup shared flake inputs | `tack dedup` |

> [!NOTE]
> on a fresh machine or CI, enable Nix's `nix-command` and `pipe-operators` features, then run `tack materialize` before evaluating.
