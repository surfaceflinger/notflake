# AGENTS.md

Project-specific guidance. The global `AGENTS.md` still applies.

## Project

- Tack + Den project, not a flake; `default.nix` evaluates Tack pins and
  dendritic Den aspects under `modules/` via `import-tree` (with `root = ./.`
  in `specialArgs` for path concatenation such as `root + "/secrets/..."`).
- Tack pins inputs in `.tack/pins.toml` and locks them in
  `.tack/pins.lock.json`; `.tack/default.nix` is the generated resolver. Use
  `tack update`, `tack update <group|pin>`, `tack look`, `tack tree`, and
  `tack dedup`; the CLI is installed via `programs.tack.enable`. Pins are
  grouped into `core`, `desktop`, `services`, and `packages`; `[all_follow]` keeps shared
  flake dependencies on our pins.
- `nixpkgs` tracks upstream `NixOS/nixpkgs` (`nixos-unstable-small`) and
  `home-manager` tracks `nix-community/home-manager` (`master`) with vendored
  PR patches under `.tack/patches/`. On a fresh machine or CI, run
  `tack materialize` before evaluating so patched trees exist in the store.
- Tack `flake` pins expose evaluated flake outputs at `inputs.<name>` directly
  (for example `inputs.stylix.homeModules.stylix`,
  `inputs.niri.packages.${system}.niri`); `fetch` pins expose raw source trees.
- Dendritic layout under `modules/` (every `.nix` file is auto-imported;
  never use `default.nix` import-lists or `../` parent hops):
  - `modules/den/`: Den setup, package outputs, checks, and formatting.
  - `modules/core/`: `den.aspects.core` (`nixos` base), included by every host
    via `den.schema.host.includes`.
  - `modules/desktop/`: `den.aspects.desktop` (`nixos` + `homeManager`),
    session-agnostic universal graphical environment, baseline desktop apps,
    and stylix theme.
  - `modules/niri/`: `den.aspects.niri` (`nixos` + `homeManager`).
  - `modules/mixins/`: reusable hardware/role aspects (`baremetal`, `ethereum`,
    `gaming`, `intel`, `laptop`, `mdns`, `networkmanager`, `ryzen`,
    `secureboot`, `server`, `telemetry`, `tower`, `tpm20`, `virtualisation`,
    `vm`, `www`).
  - `modules/users/`: `den.aspects.user` (universal `homeManager` defaults),
    `modules/users/nat/nat.nix` (`den.aspects.nat`), and
    `modules/users/nat/desktop/` (`den.aspects.nat.desktop`, auto-included on
    desktop hosts via `policy.when` + `hasAspect`). `den.schema.user.includes`
    attaches `define-user` and `host-aspects` to every user so any host
    aspect's `homeManager` config forwards automatically. The reverse direction
    uses `den.batteries.user-aspects` on the host schema for user-owned `nixos`
    settings such as `nat`'s boot-only Downloads cleanup.
  - `modules/hosts/<host>/`: host declarations, `includes`, and host-owned
    `nixos` / `homeManager` modules. `inputs` and `root` are passed at the
    top-level dendritic module header (`{ inputs, root, ... }:`).
- Packages: `packages/<name>/default.nix` is exposed through `packages.<system>`
  via `lib.makeScope` in `modules/den/packages.nix` (referenced as
  `self.packages.${pkgs.stdenv.hostPlatform.system}.<name>`).

## Desktop modules

- `modules/desktop` (`den.aspects.desktop`) is session-agnostic: everything a
  graphical host needs regardless of which session runs (fonts, portal enable,
  bluetooth, logind power key, gtk/qt theming, desktop apps, session
  variables). Sessions opt in on top of it.
- Sessions are separate aspects and are not included by `desktop`:
  `modules/niri` (`den.aspects.niri`, combining `nixos` and `homeManager`).
  `modules/desktop/stylix.nix` holds the stylix base config (scheme, cursor,
  icons, enabled targets), while `modules/niri/niri.nix` imports
  niri-flake's stylix target to paint niri decorations.
- The niri config is generated from `programs.niri.settings`
  (niri-flake's home-manager module, `inputs.niri-flake.homeModules.config`)
  against the running niri version (`inputs.niri`).
- niri accepts a single `binds` node in the whole generated config, so all
  keymaps live in `modules/niri/hotkeys.nix` even when the bind belongs
  to another component (ashell IPC keys, the hyprlock bind).
- Niri component `window-rule` blocks (`launcher`, `polkit`, `tui`) are
  appended from their own files; general app rules live in
  `modules/niri/niri.nix`.

## Theme

- Everything comes from stylix (`modules/desktop/stylix.nix`): the generic
  `default-dark` scheme from `pkgs.base16-schemes` by default (overridden to
  `modules/users/nat/desktop/pink-dark.yaml` for `nat`), fonts, cursor, icons,
  and `autoEnable = true` with explicit `enable = false` for gnome (no GNOME
  Shell), river (unused), mangohud (manual interpolation), and wpaperd
  (directory cycling).
- Reference `config.lib.stylix.colors` (`.withHashtag` when the consumer wants
  `#rrggbb` strings) and `config.stylix.fonts.*`.
- Do not hardcode UI colors, font names, radii, blur or opacity in a home
  module. Package names such as the icon theme (`oxygen`) are not colors and
  may be written literally.
- Theme consuming configs: ashell, bluetuith, wifitui, raffi, hyprtoolkit,
  ghostty, halloy, k9s, mangohud, notepad-next, opencode, qt6ct, rmpc,
  schizofox, telegram, vesktop, niri via niri-flake, and GTK settings.

## Commands

- Evaluate a host:
  ```sh
  nix eval --raw --impure --expr 'let n = import ./default.nix; in n.nixosConfigurations.blahaj.config.system.build.toplevel.drvPath'
  ```
- Build a package with the same pattern, ending at
  `n.packages.x86_64-linux.<name>`, or `nix build -f . packages.x86_64-linux.<name>`.
- Build a host with `nixos-rebuild build --file . -A nixosConfigurations.<host>`.
- Format with treefmt: `nix run --impure -f . formatter.x86_64-linux -- --ci`
  (config in `modules/den/formatting.nix`, also exposed as `checks.x86_64-linux.formatting`).
- Validating session configs: building the generated config file runs the
  program's own checker, e.g.
  ```sh
  nix build --impure --expr 'let n = import ./default.nix; in n.nixosConfigurations.djungelskog.config.home-manager.users.nat.xdg.configFile.niri-config.source'
  ```
  which runs `niri validate`; the same works for `"raffi/raffi.yaml"`
  (schema check) and the ashell TOML.

## Style

- `nixfmt`; check with `nixfmt --check -s`.
- Prefer pipe operators (`|>`) for transformation chains; keep simple calls simple.
- Comments lowercase and only non-obvious `why`; no changelog/narration comments.
- Closure size matters; prefer small packages/wrappers and measure before adding
  heavy dependencies.

## Packages

- Pin external sources under `[inputs.packages]` in `.tack/pins.toml`.
  `[groups.packages]` defaults to `type = "fetch"`; use `fetch_mode = "build"`
  for lazy trees or `type = "fixed"` for archives and files. `modules/den/packages.nix`
  exposes `inputs` and `colors` in the package scope so each package takes what it needs.

## Checks

- `nix build --no-link -f . checks.x86_64-linux` runs formatting and tests for
  cpp-mcp, Grafana dashboards, MiniDLNA and Swift backups. Also run
  `git diff --check`.
- `nixfmt --check -s` and `ruff format --check` for standalone checks; Nix
  cleanup with `statix fix .`, `deadnix -e .`, and `nixfmt -s .` (exclude
  `.tack/` since it is generated).
- Evaluate the affected host. Full builds only when the pinned nixpkgs is cached.
- Check duplicate NixOS definitions with `./scripts/check-redundant-options.sh [host]`.
- Do not eval every host by default: evaluate `djungelskog` only, and add another
  host only when the change touches it, since each eval costs about 25s.

## Commits

- One logical change per commit; if a file carries unrelated edits, stage
  them separately instead of bundling.
- Prefix the subject with the repo-relative path that changed:
  `modules/niri/idle: use the running niri cli`,
  `modules/hosts/djungelskog: drop the keyd remap`, `AGENTS.md: describe ...`.
  Never use a bare file or module basename such as `niri/idle:` or
  `opencode:`.
- When a change spans several files in one tree, name the shared directory
  (`modules/desktop: theme everything through stylix`); for parallel trees use
  brace shorthand (`modules/{desktop,users/nat}: split personal desktop apps`).
- Subject is lowercase and imperative, no trailing period, no changelog
  phrasing; the why and the detail belong in the body.
- End with `Assisted-by: harness:modelslug`; wrap bodies at 72 columns.
- Do not push unless asked.
