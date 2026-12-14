# AGENTS.md

Project-specific guidance. The global `AGENTS.md` still applies.

## Project

- Tack + Den project, not a flake; `default.nix` evaluates Tack pins and Den
  modules under `den/`.
- Tack pins inputs in `.tack/pins.toml` and locks them in
  `.tack/pins.lock.json`; `.tack/default.nix` is the generated resolver. Use
  `tack update`, `tack update <group|pin>`, `tack look`, `tack tree`, and
  `tack dedup`; the CLI is installed via `programs.tack.enable`. Pins are
  grouped into `core`, `desktop`, and `services`; `[all_follow]` keeps shared
  flake dependencies on our pins.
- `nixpkgs` is `surfaceflinger/natpkgs` (`natpkgs` branch), so pinned revisions
  may be uncached; prefer evaluating or testing packages against registry
  nixpkgs when a full build is expensive.
- Tack `flake` pins expose evaluated flake outputs at `inputs.<name>` directly
  (for example `inputs.stylix.homeModules.stylix`,
  `inputs.niri.packages.${system}.niri`); `fetch` pins expose raw source trees.
- Hosts: `den/hosts/<host>.nix` declares the Den host and aspect, while
  `hosts/<host>/configuration.nix` holds the host NixOS configuration.
- Shared modules: `modules/nixos/`, `modules/home/`. Den aspects live in `den/`;
  `den/aspects/core.nix` applies `modules/nixos/common` to every host and
  `den/users/nat.nix` owns the `nat` user and Home Manager configuration.
- Packages: `packages/<name>/default.nix` is exposed through `overlay.nix` as
  `pkgs.<name>` and through the Den packages output.

## Desktop modules

- `modules/nixos/desktop-env` is session-agnostic: everything a graphical host
  needs regardless of which session runs (fonts, portal enable, bluetooth,
  logind power key, gtk theming packages, session variables). Sessions opt in
  on top of it.
- Sessions are separate modules and are not imported by `desktop-env`:
  `modules/nixos/niri` (`compositor.nix`, `ly.nix`, `portal.nix`,
  `lock.nix`). Hosts pick it in their `imports`.
- The niri home session lives in `modules/home/niri`, one file per component
  (`ashell`, `compositor`, `hotkeys`, `idle`, `launcher`, `lock`, `nightlight`,
  `polkit`, `portal`, `tui`, `wallpaper`), all pulled in by `default.nix`.
  `modules/home/desktop/stylix.nix` holds the stylix base config (scheme,
  cursor, icons, enabled targets), while `modules/home/niri/compositor.nix`
  imports niri-flake's stylix target to paint niri decorations.
- The niri config is generated from `programs.niri.settings`
  (niri-flake's home-manager module, `inputs.niri-flake.homeModules.config`)
  against the running niri version (`inputs.niri`).
- niri accepts a single `binds` node in the whole generated config, so all
  keymaps live in `modules/home/niri/hotkeys.nix` even when the bind belongs
  to another component (ashell IPC keys, the hyprlock bind).
- Per-component `window-rule` blocks are appended from their own files.

## Theme

- Everything comes from stylix (`modules/home/desktop/stylix.nix`): the
  vendored `moss-grey` base16 scheme, fonts, cursor, icons, and
  `autoEnable = true` with explicit `enable = false` for gnome (dconf owned
  by `dconf.nix`), mangohud (manual interpolation), and wpaperd (directory
  cycling).
- Reference `config.lib.stylix.colors` (`.withHashtag` when the consumer wants
  `#rrggbb` strings) and `config.stylix.fonts.*`.
- Do not hardcode UI colors, font names, radii, blur or opacity in a home
  module. Package names such as the icon theme (`oxygen`) are not colors and
  may be written literally.
- Theme consuming configs: ashell, bluetuith, wifitui, raffi, hyprtoolkit,
  ghostty, halloy, k9s, mangohud, notepad-next, opencode, qt6ct, schizofox,
  telegram, vencord, niri via niri-flake, and GTK/dconf settings.

## Commands

- Evaluate a host:
  ```sh
  nix eval --raw --impure --expr 'let n = import ./default.nix; in n.nixosConfigurations.blahaj.config.system.build.toplevel.drvPath'
  ```
- Build a package with the same pattern, ending at
  `n.packages.x86_64-linux.<name>`, or `nix build -f . packages.x86_64-linux.<name>`.
- If the pinned set is uncached, test packages against registry nixpkgs:
  ```sh
  nix build --impure --expr 'let p = import (builtins.getFlake "nixpkgs") {}; in p.callPackage ./packages/<name> {}'
  ```
- Den nh wrappers are available from the non-flake shell:
  `nix-shell -A den.sh --run '<host> build'` or
  `nixos-rebuild build --file . -A nixosConfigurations.<host>`.
- Format with treefmt: `nix run --impure -f . formatter.x86_64-linux -- --ci`
  (config in `treefmt.nix`, also exposed as `checks.x86_64-linux.formatting`).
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

- Keep packages self-contained: pin sources with `fetchFromGitHub`/`fetchurl`
  instead of importing Tack or project inputs.
- New packages should build against registry nixpkgs and run upstream tests if
  present.

## Checks

- `nix run --impure -f . formatter.x86_64-linux -- --ci` covers `nixfmt`,
  `deadnix`, `statix`, `ruff-format`, and `shellcheck`; `git diff --check`.
- `nixfmt --check -s` and `ruff format --check` for standalone checks; Nix
  cleanup with `statix fix .`, `deadnix -e .`, and `nixfmt -s .` (exclude
  `.tack/` since it is generated).
- Evaluate the affected host. Full builds only when the pinned nixpkgs is cached.
- Do not eval every host by default: evaluate `djungelskog` only, and add another
  host only when the change touches it, since each eval costs about 25s.

## Commits

- One logical change per commit; if a file carries unrelated edits, stage
  them separately instead of bundling.
- Prefix the subject with the repo-relative path that changed:
  `modules/home/niri/idle: use the running niri cli`,
  `hosts/djungelskog: drop the keyd remap`, `AGENTS.md: describe ...`.
  Never use a bare file or module basename such as `niri/idle:` or
  `opencode:`.
- When a change spans several files in one tree, name the shared directory
  (`modules/home: theme everything through stylix`); for parallel trees use
  brace shorthand (`modules/{nixos,home}/gnome: drop the GNOME session`).
- Subject is lowercase and imperative, no trailing period, no changelog
  phrasing; the why and the detail belong in the body.
- End with `Assisted-by: harness:modelslug`; wrap bodies at 72 columns.
- Do not push unless asked.
