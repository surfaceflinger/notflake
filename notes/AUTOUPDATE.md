# Auto-updates (`comin`)

## TL;DR

- **Hacking on a box with a dirty tree:**
  1. `run0 comin suspend`
  2. Edit and run `nixos-rebuild test` / `switch`
  3. Commit and push to `master`
  4. `run0 comin resume && run0 comin fetch`
- **Testing on one host without SSH:** push a branch named `testing-<hostname>` on top of `master`.
- **Forgot if it's paused or what it's doing?** Run `comin status`.

## Wait, will `comin` immediately undo my dirty `nixos-rebuild switch`?

**Usually no.**

- `comin` remembers the last **Git commit SHA** it deployed in `/var/lib/comin`.
- If `master` on GitHub has **not** moved, `comin` sees "same commit, nothing to do" and leaves your dirty switch alone.
- It **will** overwrite your dirty tree if:
  - A new commit lands on `master` (push from another box, merged PR, etc.) while you are still hacking.
  - `comin` had not finished deploying the current `master` yet.

So run `run0 comin suspend` first anyway and stop thinking about it.

## What each machine does

Every host polls `origin` (`master`) every **5 minutes** (`300s`):

| Type | Hosts | Operation | Extra |
| --- | --- | --- | --- |
| Servers | `jattelik`, `skogsduva`, `symfonisk` | `switch` | Reboots around `04:00` (+0-30m) only if kernel, initrd, or systemd changed |
| Desktops / towers | `blahaj` | `boot` | Applies on next reboot, never switches your live session |
| Laptops | `djungelskog`, `sjorapport` | `boot` | **AC power only** (udev starts `comin.service` when plugged in, stops it on battery) |

Config lives in [autoupdate.nix](../modules/core/autoupdate.nix).

## Workflow 1: Hacking directly on a machine (dirty tree)

```sh
# 1. Pause comin (stops any running build, blocks new deploys)
run0 comin suspend

# 2. Do your thing
nixos-rebuild test -f . -A nixosConfigurations.<host>
# or switch when ready

# 3. When it works: commit and push to master

# 4. Unpause and sync right away (instead of waiting 5 min)
run0 comin resume
run0 comin fetch
```

- `suspend` stays paused until you run `resume`, restart `comin`, or reboot.
- If a deploy was already *applying* when you ran `suspend`, it finishes that one and then pauses.

## Workflow 2: Testing on one host with `testing-<hostname>`

Good when you don't want to SSH in or risk locking yourself out:

```sh
# 1. Branch off master (name MUST be testing-<hostname>)
git checkout -b testing-skogsduva master

# 2. Commit and push (force-pushing this branch later is fine)
git push -u origin testing-skogsduva
```

- `comin` watches `testing-<hostname>` automatically by default.
- It only runs `switch-to-configuration test`, so the **bootloader is untouched**. If you break networking or SSH, a reboot rolls back.
- Keep `testing-<hostname>` rebased on top of `master`.
- When it works: fast-forward/merge into `master`, push `master`, and delete `testing-<hostname>`.

## Cheat sheet

| Command | What it does |
| --- | --- |
| `comin status` | Quick check: paused? last commit? current state? |
| `comin watch` | Live view of what `comin` is doing |
| `run0 comin suspend` | Pause builds and deploys |
| `run0 comin resume` | Resume builds and deploys |
| `run0 comin fetch` | Poll GitHub right now |
| `journalctl -u comin -f` | Follow `comin` logs |
