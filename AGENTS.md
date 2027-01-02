# AGENTS.md

Project-specific guidance. Global `AGENTS.md` still applies.

## Project

- Tack + Den (not a flake). `default.nix` evaluates Tack pins and auto-imports every `.nix` file under `modules/` via `import-tree` (`root = ./.` in `specialArgs` for `root + "/secrets/..."`). Never use `default.nix` import-lists or `../` hops.
- Tack: pins in `.tack/pins.toml` (groups: `core`, `desktop`, `services`, `packages`; `[all_follow]` aligns shared flake deps), locked in `.tack/pins.lock.json`, resolved by generated `.tack/default.nix`. CLI (`programs.tack.enable`): `tack update [group|pin]`, `look`, `tree`, `dedup`. `flake` pins expose outputs at `inputs.<name>`; `fetch` pins expose source trees.
- `nixpkgs` tracks `nixos-unstable-small` and `home-manager` tracks `master`; `nixpkgs`, `home-manager`, and `base16` carry vendored PR patches under `.tack/patches/`. Run `tack materialize` on a fresh machine or CI before evaluating.
- `modules/` layout:
  - `den/`: Den setup, packages, checks, formatting.
  - `core/`: `den.aspects.core` (`nixos` base, included by every host via `den.schema.host.includes`).
  - `desktop/`: `den.aspects.desktop` (`nixos` + `homeManager`), session-agnostic graphical base and stylix theme.
  - `niri/`: `den.aspects.niri` (`nixos` + `homeManager`), opted in separately from `desktop`.
  - `mixins/`: `baremetal`, `ethereum`, `gaming`, `intel`, `laptop`, `mdns`, `networkmanager`, `ryzen`, `secureboot`, `server`, `telemetry`, `tower`, `tpm20`, `virtualisation`, `vm`, `www`.
  - `users/`: `den.aspects.user` (universal `homeManager` defaults), `users/nat/nat.nix` (`den.aspects.nat`), `users/nat/desktop/` (`den.aspects.nat.provides.desktop`, auto-included on desktop hosts via `policy.when` + `hasAspect`). `den.schema.user.includes` attaches `define-user` and `host-aspects` so host aspects' `homeManager` forwards automatically; `den.batteries.user-aspects` forwards user-owned `nixos` settings (e.g. `nat`'s boot-only Downloads cleanup).
  - `hosts/<host>/`: host declarations, `includes`, host-owned `nixos`/`homeManager` (`{ inputs, root, ... }:` at top level).
- Packages: `packages/<name>/default.nix` exposed via `lib.makeScope` in `modules/den/packages.nix` (scope provides `inputs`, `colors`; reference as `self.packages.${pkgs.stdenv.hostPlatform.system}.<name>`). Pin sources under `[inputs.packages]` (`[groups.packages]` defaults to `type = "fetch"`; use `fetch_mode = "build"` for lazy trees or `type = "fixed"` for archives/files).

## Desktop & Theme

- `modules/desktop` holds session-agnostic graphical config (fonts, portals, bluetooth, logind power key, gtk/qt, baseline apps, session vars). `modules/desktop/stylix.nix` sets base stylix config (`default-dark` from `pkgs.base16-schemes`, overridden to `modules/users/nat/desktop/pink-dark.yaml` for `nat`; fonts, cursor, icons; `autoEnable = true`, explicit `enable = false` for `gnome`, `river-classic`, `mangohud`, `wpaperd`).
- `modules/niri/niri.nix` imports niri-flake's stylix target. Config is generated from `programs.niri.settings` (`inputs.niri-flake.homeModules.config`) against `inputs.niri`. niri allows one `binds` node, so all keymaps live in `modules/niri/hotkeys.nix` (including ashell/hyprlock). Component `window-rule` blocks live with `launcher`, `polkit`, `tui`; general rules in `niri.nix`.
- Use `config.lib.stylix.colors` (`.withHashtag` for `#rrggbb`) and `config.stylix.fonts.*`. Never hardcode UI colors, fonts, radii, blur, or opacity in home modules (package names like `kaze-icons` are fine).
- Consumers: ashell, bluetuith, wifitui, raffi, hyprtoolkit, ghostty, halloy, k9s, mangohud, notepad-next, opencode, qt6ct, rmpc, schizofox, telegram, vesktop, niri (via niri-flake), GTK.

## CI

- `.github/workflows/update-pins.yml`: runs every 4 days (`0 3 */4 * *`) and manually; uses `NixOS/nix-installer-action` + `Mic92/hestia` (`upstream-cache-filter: true` on write jobs, `read-only: true` on `summarize`). Updates all `tack` pins, diffs host `.drv` closures via `dix` (shared vs host-only), scans old/new CVEs via `nixploit` (warns/skips on feed failure), checks cache weather & builds uncached drvs (`x86_64-linux` on `ubuntu-latest`, `aarch64-linux` on `ubuntu-24.04-arm`), summarizes pins & proposes eval/build fixes via read-only `opencode2` (`OPENCODE_GO_API_KEY`, `opencode-go/deepseek-v4.1-flash`, `chmod -R a-w` checkout + `read`/`glob`/`grep`/`list`-only policy), and force-updates a single rolling PR on `chore/update-pins`.
- `.github/workflows/hestia-gc.yml`: daily Hestia cache GC (`workflow_dispatch` supports `dry-run`). `.github/dependabot.yml`: weekly `github-actions` updates, 7d cooldown, single grouped PR.
- `scripts/pin-update-report.py`: `click`/`tabulate`/`pydantic` via `.tack` nixpkgs shebang (`report`, `check-builds`, `render-weather`, `self-test`).
- Workflow hygiene: audit with `zizmor --pedantic .github` (40-char SHA-pinned actions, top-level `permissions: {}`, documented permissions, no `${{ }}` in `run:`).

## Commands & Checks

- Eval host (default to `djungelskog` only, ~25s/host; add others only when touched):
  `nix eval --raw --impure --expr 'let n = import ./default.nix; in n.nixosConfigurations.djungelskog.config.system.build.toplevel.drvPath'`
- Build host/package (full host builds only when cached): `nixos-rebuild build --file . -A nixosConfigurations.<host>`, `nix build -f . packages.x86_64-linux.<name>`.
- Validate session configs via program checkers (`niri validate`, raffi schema, ashell TOML):
  `nix build --impure --expr 'let n = import ./default.nix; in n.nixosConfigurations.djungelskog.config.home-manager.users.nat.xdg.configFile.niri-config.source'`
- Format & checks: `nix run --impure -f . formatter.x86_64-linux -- --ci` (`modules/den/formatting.nix`), `nix build --no-link -f . checks.x86_64-linux` (formatting + tests for cpp-mcp, Grafana dashboards, MiniDLNA, Swift backups), `./scripts/pin-update-report.py self-test`, `./scripts/check-redundant-options.sh [host]`, `git diff --check`.
- Standalone cleanup (exclude `.tack/`): `nixfmt --check -s`, `ruff format --check`, `statix fix .`, `deadnix -e .`, `nixfmt -s .`.

## Style & Commits

- `nixfmt` (`nixfmt --check -s`), pipe operators (`|>`) for chains, lowercase `why`-only comments (no narration), optimize closure size.
- One logical change per commit; split unrelated edits. Prefix subject with repo-relative path (`modules/niri/idle: ...`, `modules/{desktop,users/nat}: ...`, `AGENTS.md: ...`), never bare basenames.
- Lowercase imperative subject, no trailing period, no changelog phrasing; wrap body at 72 cols; end with `Assisted-by: harness:modelslug`. Do not push unless asked.
