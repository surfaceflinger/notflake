# Repository structure

[`default.nix`](../default.nix) evaluates the project without a `flake.nix`.
See the [README](../README.md) for setup, builds, formatting and pin updates.

## Evaluation

1. **Tack** resolves the pins in [`.tack/pins.toml`](../.tack/pins.toml).
   `default.nix` uses the lockfile's `$declared` index to select the project's
   inputs. Flake inputs expose outputs directly; fetch inputs expose source trees.
2. **import-tree** loads the `.nix` files under `modules/` into one evaluation.
   Paths starting with `_` are skipped. Each module can request `inputs`, `self`
   and `root` at its top level. Use `root + "/secrets/..."` for repo-relative paths.
3. **Den** combines named aspects into hosts, users and per-system outputs.
   `default.nix` returns `config.flake`, exposing `nixosConfigurations`,
   `packages`, `formatter` and `checks` directly.

## Where things live

| Path | Responsibility |
| --- | --- |
| [`modules/den/`](../modules/den/) | Host and user defaults, nixpkgs overlays, local package scope and formatting checks |
| [`modules/core/`](../modules/core/) | Base NixOS settings for every host, including networking and Tailscale |
| [`modules/desktop/`](../modules/desktop/) | Shared graphical environment, applications and Stylix theme |
| [`modules/niri/`](../modules/niri/) | Niri session, its components and all key bindings |
| [`modules/mixins/`](../modules/mixins/) | Optional hardware and role aspects such as `laptop`, `gaming` and `telemetry` |
| [`modules/hosts/`](../modules/hosts/) | Host declarations, aspect selections, hardware and local services |
| [`modules/users/`](../modules/users/) | Shared Home Manager defaults and personal configuration under `nat/` |
| [`packages/`](../packages/) | Local package definitions, one directory per package |
| [`keys/`](../keys/) and [`secrets/`](../secrets/) | Public keys, encrypted files and agenix recipients |

## How settings reach a host or user

The assignment inside a file determines its scope. Several files can contribute
to the same aspect. For example, `gaming.nix` and `mangohud.nix` both define
parts of `den.aspects.gaming`.

[`modules/den/den.nix`](../modules/den/den.nix) sets the forwarding rules:

- Every host includes `core` and `nixpkgs`. `user-aspects` also delivers the
  `nixos` settings of users declared on that host.
- Every user gets `define-user`, shared `user` defaults and `host-aspects`.
  A host's `homeManager` settings apply to each declared user. The `user`
  class supplies account fields under `users.users.<name>`.
- `policy.when` checks which aspects are present. For example, `nat.desktop`
  applies to `nat` on graphical hosts, and full `telemetry` enables Caddy
  metrics on hosts with `www`. Laptops include just `telemetry.node`.

| Scope | Assignment under `den.aspects` |
| --- | --- |
| All hosts | `core.nixos` |
| All users | `user.homeManager` |
| All graphical sessions | `desktop.nixos` or `desktop.homeManager` |
| Niri sessions | `niri.homeManager` |
| `nat` on every host where declared | `nat.user`, `nat.nixos` or `nat.homeManager` |
| `nat` on graphical hosts | `nat.desktop.homeManager` |
| System settings on graphical hosts where `nat` is declared | `nat.desktop.nixos` |
| `nat` on `blahaj` only | `blahaj.provides.nat.homeManager` |

## Common tasks

- **Add a host:** create `modules/hosts/<name>/host.nix`, declare
  `den.hosts.<system>.<name>.users.nat = { };` and select aspects in
  `den.aspects.<name>.includes`. See [djungelskog](../modules/hosts/djungelskog/host.nix).
  Select `desktop` and `niri` separately for a graphical Niri host.
- **Add a package:** create `packages/<name>/default.nix`. The [package scope](../modules/den/packages.nix)
  discovers it and resolves dependencies on sibling packages through `callPackage`.
  Pin external sources in Tack's `packages` group and pass them via `packageArgs`.
  Use `self.packages.${pkgs.stdenv.hostPlatform.system}.<name>` in modules.
- **Check overlapping definitions:** run `./scripts/check-redundant-options.sh <host>`
  to compare local NixOS settings with upstream definitions.
- **Stream a backup:** with Swift credentials, `BUCKET` and `EXPIRY` (seconds)
  set, use `swift-backup command [args...]` to catch a failing producer and
  discard its partial upload. Standard input still works for existing files;
  a separate pipeline cannot pass the producer's exit status to `swift-backup`.
