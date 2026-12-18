# Repo structure (for dummies)

This repo builds NixOS configs, Home Manager configs, local packages, and formatting checks **without flakes**. It uses three small tools, each doing one job:

1. **tack** pins and fetches dependencies (replaces `flake.lock` or `npins`).
2. **import-tree** auto-imports every `.nix` file under `modules/` (replaces manual `imports = [ ... ]` lists).
3. **den** connects hosts, users, features, and outputs together (replaces `flake-parts`, `blueprint`, or `nilla-utils`).

---

## The big picture

```mermaid
flowchart TD
  T[".tack/pins.toml + pins.lock.json<br/>(tack resolver)"] --> D["default.nix<br/>(14 lines)"]
  I["import-tree ./modules<br/>(loads every .nix file flat)"] --> D
  D --> E["lib.evalModules<br/>specialArgs: inputs, self, root"]
  E --> DEN["den<br/>(resolves hosts, users, aspects, outputs)"]
  DEN --> OUT["config.flake (unwrapped by default.nix)"]
  OUT --> N["nixosConfigurations.*"]
  OUT --> P["packages.&lt;system&gt;.*"]
  OUT --> C["checks.&lt;system&gt;.formatting"]
  OUT --> F["formatter.&lt;system&gt;"]
```

When you run `nixos-rebuild build --file . -A nixosConfigurations.djungelskog` or `nix-build -A packages.x86_64-linux.caddy-desec`:

1. Nix evaluates `default.nix`.
2. `default.nix` reads `.tack`, keeps only the declared pins in `inputs`, and passes `inputs`, `self`, and `root = ./.` to `lib.evalModules`.
3. `inputs.import-tree ./modules` recursively imports **every `.nix` file** under `modules/` into one module evaluation.
4. `den` (loaded in `modules/den/den.nix`) reads all `den.*` definitions and produces `config.flake`.
5. `default.nix` returns `.config.flake` directly, so callers never have to type `flake.nixosConfigurations...`.

> **Why does it say `config.flake` if we do not use flakes?**
> Den uses the name `flake` as its output container so it can work identically with or without `flake-parts`. It is just an attribute name; `default.nix` unwraps it right away.

---

## Directory map

```text
default.nix           14-line entrypoint: tack -> import-tree -> den -> outputs
.tack/
  pins.toml           declared inputs, groups, [all_follow], PR patches
  pins.lock.json      locked commits/hashes + "$declared" index
  default.nix         generated resolver (do not edit by hand)
  patches/, diffs/    vendored upstream PR patches for nixpkgs & home-manager
packages/             self-contained local packages (<name>/default.nix)
secrets/              agenix-encrypted .age files (referenced via `root + "/secrets/..."`)
keys/                 SSH public keys (referenced via `root + "/keys/..."`)
scripts/              helper scripts (e.g. check-redundant-options.sh)
notes/                human docs (like this file)
modules/              ALL NixOS / HM / Den modules (auto-imported by import-tree)
  den/                repo wiring: Den setup, local packages, treefmt
  core/               base NixOS config on every host (den.aspects.core)
  users/              shared user defaults (den.aspects.user) + nat (den.aspects.nat)
  desktop/            graphical base + apps + stylix theme (den.aspects.desktop)
  niri/               niri session (den.aspects.niri)
  mixins/             reusable hardware/role blocks (gaming, intel, vm, virtualisation, ...)
  hosts/<host>/       host declaration + host-specific config
```

Notice there are **no `default.nix` import lists** under `modules/` and **no `../` relative hops**.

---

## Tool 1: `tack` (dependency pinning)

`tack` is like `npins`, except it understands `flake.nix` files natively while keeping your own project on non-flake Nix.

### Key files
- **`.tack/pins.toml`**: what you edit. Inputs are grouped into `core`, `desktop`, and `services` so you can update them together (`tack update core`).
- **`.tack/pins.lock.json`**: exact revisions and NAR hashes. It also has a `"$declared"` map listing only top-level pins you declared yourself.
- **`.tack/default.nix`**: generated Nix code that fetches pins, applies patches, evaluates flake inputs, and wires `follows`.

### Why `default.nix` uses `builtins.intersectAttrs`
Importing `.tack` returns your pins **plus** Tack's internal keys (`_meta`, `_patched`, `__functor`) and auto-synthesized `[all_follow]` targets (`flake-parts`, `flake-utils`, `nixpkgs-lib`, `default`). Intersecting with `pins.lock.json`'s `"$declared"` gives `inputs` only the pins you asked for.

### `type = "flake"` vs `type = "fetch"`
- Default (`type = "flake"`): Tack evaluates the repo's `flake.nix`, so you get `inputs.stylix.homeModules.stylix` or `inputs.niri.packages.${system}.niri`.
- `type = "fetch"`: Tack gives you the raw source tree without evaluating `flake.nix` or fetching its sub-inputs. Used for `agenix`, `nixos-hardware`, `srvos`, `nano-syntax-highlighting`, `blahajpl-homepage`, and `monero-banlist`.

### `[all_follow]`
Works like flake `inputs.foo.inputs.nixpkgs.follows = "nixpkgs"`, except repo-wide. Any input with `nixpkgs`, `home-manager`, `flake-parts`, `flake-utils`, `nixpkgs-lib`, or `systems` automatically follows our pin instead of downloading duplicates.

### Patches
`nixpkgs` and `home-manager` carry upstream PR URLs in `patches = [ ... ]`. Tack vendors them under `.tack/patches/` and builds patched source trees into `/nix/store`. On a fresh machine, run `tack materialize` before evaluating.

---

## Tool 2: `import-tree` (auto-importing)

`inputs.import-tree ./modules` walks `modules/` recursively and imports every `.nix` file (ignoring non-`.nix` files like `.yaml`, `.wav`, `.patch`, `.md`, and anything with `/_` in its path).

### Important rule to internalize
**Folder names under `modules/` do not assign config to a host or aspect.** Everything is imported flat into the same top-level module evaluation.

- Putting a file in `modules/desktop/halloy.nix` does **not** make it apply to `desktop` hosts.
- What is written inside the file (`den.aspects.desktop.provides.nat.homeManager = ...`) is what decides where it lands.
- Folders are strictly for human navigation.

Compare that with `blueprint`, where the folder path *is* the wiring (`hosts/foo/` becomes `nixosConfigurations.foo`, `packages/bar/` becomes `packages.bar`).

---

## Tool 3: `den` (connecting everything)

Den is a feature-first module organizer. Instead of writing "host `blahaj` imports these 12 files", you define named **aspects** (features) that can hold config for multiple targets (`nixos`, `homeManager`, `user`) at once.

### Core concepts

| Concept | What it means here | Example in this repo |
|---|---|---|
| **Entity** | A host or user that exists | `den.hosts.x86_64-linux.djungelskog.users.nat = { };` |
| **Aspect** | A named bag of config for a feature, host, or user | `den.aspects.desktop`, `den.aspects.niri`, `den.aspects.nat` |
| **Subaspect** | A nested aspect for a narrower variant | `den.aspects.virtualisation.desktop` includes `den.aspects.virtualisation` |
| **Class** | Which module system receives the config | `nixos`, `homeManager`, `user` (maps to `users.users.<name>`) |
| **Schema** | Defaults applied to *every* entity of a kind | `den.schema.host.includes = [ den.aspects.core den.aspects.nixpkgs ];` |
| **Battery** | Opt-in Den behavior | `den.batteries.define-user`, `den.batteries.host-aspects`, `den.batteries.hostname` |
| **Mutual provider** | Crossing between host and user scopes | `den.aspects.desktop.provides.nat.homeManager` |

### The scoping rule (most common source of confusion)

Den resolves each **host** and each **user** in its own scope:

- **Host scope** (`den.aspects.<host>`, everything in its `includes`, and `den.schema.host.includes`):
  - `nixos` lands in the host's NixOS config.
  - `homeManager` is **ignored by default**.
- **User scope** (`den.aspects.<user>`, everything in its `includes`, and `den.schema.user.includes`):
  - `homeManager` lands in that user's Home Manager config.
  - `user` lands in `users.users.<user>` on the host.

Two ways this repo bridges host -> user:

1. **`den.batteries.host-aspects`** (on `nat`): lets any host aspect define `homeManager = ...` and automatically forwards it to `nat`. That is how `den.aspects.desktop.homeManager` and `den.aspects.niri.homeManager` reach `nat` on desktop hosts, and do nothing on servers.
2. **`provides.<user>`** (used for `nat`-only desktop stuff like `halloy.nix` and `nat`'s desktop `home.packages`): `den.aspects.desktop.provides.nat.homeManager` pushes config **only** to `nat`, and **only** on hosts that include `den.aspects.desktop`. A second user (e.g. `guest`) on the same desktop does not get it, and `nat` on a headless server does not get it either.

### How `den.aspects.core`, `user`, `nat`, `desktop`, and `hosts` fit together

- `modules/den/den.nix`:
  - `den.default.includes`: enables `flake-scope` (gives aspects `lib`, `inputs`, `den`) and `hostname` (sets `networking.hostName`).
  - `den.schema.host.includes`: every host gets `core` and `nixpkgs`.
  - `den.schema.user.includes`: every user gets `user` (`modules/users/user.nix`, `git.nix`, `session-env.nix`) and defaults to `classes = [ "homeManager" ]`.
- `modules/users/nat.nix`: only `nat`'s account (`uid`, password hash, groups, SSH keys, `user.packages`), `programs.git.settings.user`, and `~/Downloads` tmpfile rule.
- `modules/desktop/packages.nix`:
  - `nixos.environment.systemPackages`: desktop apps for **all** users on a desktop host.
  - `provides.nat.homeManager.home.packages`: `nat`'s personal CLI/desktop apps, only on desktop hosts.
- `modules/mixins/virtualisation.nix`:
  - `den.aspects.virtualisation`: headless `libvirtd` + VFIO (used by `skogsduva`).
  - `den.aspects.virtualisation.desktop`: includes `virtualisation` plus `virt-manager` and SPICE USB redirection (used by `blahaj`, `sjorapport`).
- `modules/hosts/<host>/host.nix`: declares `den.hosts.<system>.<host>.users.nat = { };` and lists the host's `includes`.

---

## Local packages (no nixpkgs overlay)

Instead of overlaying `packages/` onto `nixpkgs`, `modules/den/packages.nix` builds a standalone scope with `lib.makeScope`:

- `packages/<name>/default.nix` is discovered by `builtins.readDir`.
- Packages inside `packages/` can still call each other through `callPackage` (for example `mpv-shader-stacks` gets `cunny` from the scope, not from `pkgs`).
- `modules/den/packages.nix` returns `scope.packages scope` so `makeScope` helpers (`callPackage`, `newScope`, ...) do not leak into `packages.<system>`.
- Modules reference local packages as `self.packages.${pkgs.stdenv.hostPlatform.system}.<name>`.
- The one remaining overlay is `inputs.llm-agents.overlays.shared-nixpkgs`, because `inputs.llm-agents.packages` currently fails without `fetchTree`.

Tradeoff: `den.aspects.packages.packages` imports a separate `inputs.nixpkgs` instance per system (`config.allowUnfree = true`), so local packages do not inherit host-level nixpkgs config or overlays.

---

## Comparison: this repo vs `flake + blueprint` vs `nilla + npins + nilla-utils`

| Feature | **notflake** (`tack + den + import-tree`) | **`flake + blueprint`** | **`nilla + npins + nilla-utils`** |
|---|---|---|---|
| Entrypoint | `default.nix` | `flake.nix` | `nilla.nix` |
| Pinning / lockfile | `.tack/pins.toml` + `.tack/pins.lock.json` | `flake.nix` `inputs` + `flake.lock` | `npins/sources.json` |
| Can consume flake inputs? | Yes (evaluated by Tack on stable Nix) | Yes (native) | Raw sources by default (or via adapter) |
| PR patches on pins | Built-in (`tack patch`) + `tack materialize` | Not built-in | Not built-in |
| Requires `flakes` flag? | **No** | **Yes** | **No** |
| How files are discovered | `import-tree ./modules` (flat, content decides) | Folder path maps 1:1 to outputs (`hosts/`, `modules/`, `packages/`) | Explicit `includes` or `nilla-utils` generators |
| Feature grouping (NixOS + HM together) | First-class (`den.aspects.<feat>.{nixos,homeManager}`) | Separate folders (`modules/nixos/`, `modules/home/`) | Separate modules/generators |
| Host definitions | `den.hosts.<system>.<name>` | `hosts/<name>/configuration.nix` | `systems.nixos.<name>` |
| Package outputs | `packages/` via `makeScope` -> `packages.<system>` | `packages/<name>/default.nix` -> `packages.<system>` | `generators.packages` -> `packages.<system>` |
| Formatter / checks | `modules/den/formatting.nix` (`treefmt-nix`) | Built-in RFC166 formatter + auto checks | `generators` / custom |
| CLI workflow | `nixos-rebuild --file . -A ...`, `nix-build -A ...`, `nix build -f . ...` | `nixos-rebuild --flake .#<host>`, `nix build .#<pkg>` | `nilla os switch`, `nilla home switch` |
| Biggest strength | Flake-free pinning of flake inputs + NixOS/HM together in one feature | Dead simple folder-to-output rules, almost zero config | Clean non-flake framework with its own `nilla` CLI |
| Biggest gotcha | Aspect scoping (`host` vs `user` vs `provides`) takes 10 min to learn | Rigid folder layout; outgrow it for complex cross-host/user logic | Extra ecosystem/CLI; flake inputs need shims |

---

## Terminology translator

| Den / notflake | Flake + blueprint | Nilla + npins + nilla-utils | Plain English |
|---|---|---|---|
| `default.nix` | `flake.nix` | `nilla.nix` | Main entry file |
| `tack` (`.tack/`) | `flake.lock` | `npins` (`npins/`) | Tool that pins external repos |
| `inputs.<name>` | `inputs.<name>` | `config.inputs.<name>` | A pinned dependency |
| `import-tree ./modules` | blueprint folder scan | `nilla-utils` generators | Auto-imports files so you do not list them |
| `den.aspects.<name>` | `nixosModules.<name>` + `homeModules.<name>` | `modules.nixos.<name>` + `modules.home.<name>` | A reusable feature |
| `den.aspects.<h>.nixos` | `hosts/<h>/configuration.nix` | `systems.nixos.<h>.modules` | A host's NixOS config |
| `den.aspects.<u>.homeManager` | `homeConfigurations.<u>` / HM user module | `systems.home.<u>` / HM module | A user's Home Manager config |
| `den.schema.host.includes` | modules imported by every host | shared NixOS modules list | Defaults for all hosts |
| `den.schema.user.includes` | modules imported by every HM user | shared HM modules list | Defaults for all users |
| `den.aspects.<a>.<b>` | extra submodule under `<a>` | variant module | Narrower sub-feature (e.g. `virtualisation.desktop`) |
| `den.aspects.desktop.provides.nat` | manual `if user == "nat"` inside desktop HM | manual conditional in module | Config only for `nat` on desktop hosts |
| `root + "/secrets/..."` | `self + "/secrets/..."` | `./secrets/...` (from root) | Path relative to repo root without `../` |
| `config.flake` | flake `outputs` | `config.systems` / `config.packages` | Final output attrset |

---

## Common recipes

- **Add a new host**: create `modules/hosts/<name>/host.nix` declaring `den.hosts.<system>.<name>.users.nat = { };` and `den.aspects.<name>.includes = [ ... ];`. No central list to edit.
- **Add a new local package**: create `packages/<name>/default.nix`. `modules/den/packages.nix` picks it up automatically; use it via `self.packages.${pkgs.stdenv.hostPlatform.system}.<name>`.
- **Add config for all hosts**: put it on `den.aspects.core.nixos` (under `modules/core/`).
- **Add config for all users (including servers)**: put it on `den.aspects.user.homeManager` (under `modules/users/`).
- **Add config for all desktop users**: put it on `den.aspects.desktop.homeManager` (HM) or `den.aspects.desktop.nixos` (system-wide).
- **Add config only for `nat` on desktop hosts**: put it on `den.aspects.desktop.provides.nat.homeManager`.
- **Add config for `nat` everywhere**: put it on `den.aspects.nat.homeManager` (or `.user` for OS account fields).
- **Update pins**: `tack update` (all), `tack update core` (group), or `tack update nixpkgs` (single pin). Check drift with `tack look`.
- **Build without `nix-command`**:
  - Host: `nixos-rebuild build --file . -A nixosConfigurations.<host>`
  - Package: `nix-build -A packages.x86_64-linux.<name>`
  - Formatter: `nix-build -A formatter.x86_64-linux && ./result/bin/treefmt --ci`
  - Format check: `nix-build -A checks.x86_64-linux.formatting`
- **Build with `nix-command`** (no flakes required):
  - Package: `nix build -f . packages.x86_64-linux.<name>`
  - Formatter: `nix run --impure -f . formatter.x86_64-linux -- --ci`

---

## Gotchas to remember

- **Flake-free does not mean zero experimental features**: `modules/core/nix.nix` enables `nix-command`, `pipe-operators`, `cgroups`, and `auto-allocate-uids`. Several files use `|>`, so a fresh machine without that `nix.conf` needs `--extra-experimental-features pipe-operators` (or `nix.conf` set up first).
- **Fresh checkout with patches**: run `tack materialize` before evaluating so patched `nixpkgs` and `home-manager` trees exist in `/nix/store`.
- **`homeManager` on a host aspect needs `host-aspects`**: `nat` includes `den.batteries.host-aspects`. If you add a second user without that battery, `den.aspects.desktop.homeManager` will silently skip them (whereas `provides.to-users` and `provides.<user>` work without the battery).
- **Directory name != aspect name**: `import-tree` flattens `modules/`. If something lands somewhere surprising, check which `den.aspects.<name>` the file writes to, not which folder it is in.
- **`den.aspects.<name>.packages` / `.checks`**: these only route to `flake.packages` / `flake.checks` because `modules/den/packages.nix` and `modules/den/formatting.nix` import `inputs.den.flakeOutputs.{packages,checks}`.
