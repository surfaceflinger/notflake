# notflake

flake-free nixos configs with `tack` and `den`. everything under `modules/` is auto-imported via `import-tree`.

## tack

pins live in `.tack/pins.toml` and lock to `.tack/pins.lock.json`.

```sh
# update everything, a group (core, desktop, services), or one pin
tack update
tack update core
tack update nixpkgs home-manager

# check for upstream updates and see if vendored PRs merged or changed
tack look

# add, refresh, or drop a patch on a pin
tack patch add nixpkgs https://github.com/NixOS/nixpkgs/pull/123456
tack patch update
tack patch rm nixpkgs https://github.com/NixOS/nixpkgs/pull/123456

# keep shared flake inputs following our pins
tack dedup
```

if you are on a fresh machine or CI, materialize patched trees into `/nix/store` before evaluating:

```sh
tack materialize
```

## nixos

```sh
nixos-rebuild switch --file . -A nixosConfigurations.<host>
nixos-rebuild boot --file . -A nixosConfigurations.<host>
nixos-rebuild build --file . -A nixosConfigurations.<host>
```

## packages and formatting

build or run local packages from `packages/`:

```sh
# nix-command
nix build -f . packages.x86_64-linux.<name>
nix run -f . packages.x86_64-linux.<name>

# legacy nix
nix-build -A packages.x86_64-linux.<name>
```

format the tree and run lints (`nixfmt`, `deadnix`, `statix`, `ruff`, `shellcheck`):

```sh
# nix-command
nix run --impure -f . formatter.x86_64-linux
nix run --impure -f . formatter.x86_64-linux -- --ci

# legacy nix
nix-build -A formatter.x86_64-linux && ./result/bin/treefmt
nix-build -A formatter.x86_64-linux && ./result/bin/treefmt --ci
nix-build -A checks.x86_64-linux.formatting
```
