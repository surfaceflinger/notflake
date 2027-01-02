#!/usr/bin/env nix
#! nix shell --impure --expr ``let l = (builtins.fromJSON (builtins.readFile ../.tack/pins.lock.json)).nixpkgs; in (import (builtins.fetchTarball { url = "https://github.com/${l.owner}/${l.repo}/archive/${l.rev}.tar.gz"; sha256 = l.narHash; }) {}).python3.withPackages (ps: [ ps.click ps.tabulate ps.pydantic ])`` --command python3
import datetime
import json
import re
import shutil
import subprocess
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from typing import Literal

import click
from pydantic import BaseModel, Field
from tabulate import tabulate

SOURCE_SUFFIXES = (
    ".patch",
    ".diff",
    ".tar.gz",
    ".tar.xz",
    ".tar.bz2",
    ".tar.zst",
    ".tgz",
    ".zip",
    ".cabal",
    ".crate",
    ".gem",
    ".whl",
)

STATUS_SYMBOLS = {
    "Added": "+",
    "Removed": "-",
    "Upgraded": "↑",
    "Downgraded": "↓",
    "Changed": "~",
    "Mixed": "~",
}

FETCH_RE = re.compile(r"(?:these (\d+) paths?|this path) will be fetched \(([^,)]+)")


class CommitEntry(BaseModel):
    sha: str
    message: str


class PinMove(BaseModel):
    name: str
    change: Literal["added", "removed", "updated"]
    type: str | None = None
    old_rev: str | None = None
    old_date: str | None = None
    new_rev: str | None = None
    new_date: str | None = None
    compare_url: str | None = None
    total_commits: int | None = None
    commits: list[CommitEntry] = Field(default_factory=list)


class PinChanges(BaseModel):
    llm_agents_rev: str | None = None
    moved_pins: list[PinMove]
    eval_errors: dict[str, str] = Field(default_factory=dict)


class UncachedDrv(BaseModel):
    drv: str
    name: str
    system: str | None = None
    hosts: list[str] = Field(default_factory=list)


class HostWeather(BaseModel):
    system: str | None = None
    error: str | None = None
    fetched_summary: str | None = None
    trivial_local_count: int = 0
    uncached: list[UncachedDrv] = Field(default_factory=list)


class WeatherReport(BaseModel):
    hosts: dict[str, HostWeather]
    uncached_by_arch: dict[str, list[UncachedDrv]] = Field(default_factory=dict)


class BuildShard(BaseModel):
    id: str
    arch: str
    runner: str
    mode: Literal["shard", "checks"] = "shard"
    hosts: list[str] = Field(default_factory=list)
    targets: list[UncachedDrv] = Field(default_factory=list)


class ShardPlan(BaseModel):
    shards: dict[str, BuildShard] = Field(default_factory=dict)


class BuildItem(BaseModel):
    name: str
    drv: str
    hosts: list[str] = Field(default_factory=list)
    arch: str | None = None
    outputs: list[str] = Field(default_factory=list)


class BuildFailure(BuildItem):
    log_tail: str = ""
    unfinished: list[BuildItem] = Field(default_factory=list)


class BuildResult(BaseModel):
    arch: str
    total: int = 0
    passed: list[BuildItem] = Field(default_factory=list)
    failed: list[BuildFailure] = Field(default_factory=list)


class MergedBuilds(BaseModel):
    checked_arches: list[str] = Field(default_factory=list)
    passed: list[BuildItem] = Field(default_factory=list)
    failed: list[BuildFailure] = Field(default_factory=list)


class WeatherAndBuilds(WeatherReport):
    builds: MergedBuilds = Field(default_factory=MergedBuilds)


class CveFinding(BaseModel):
    id: str
    package: str
    version: str = ""
    cvss: float | None = None
    known_exploited: bool = False
    description: str = ""
    hosts: list[str] = Field(default_factory=list)


class NixploitReport(BaseModel):
    scanned_hosts: int = 0
    fixed: list[CveFinding] = Field(default_factory=list)
    introduced: list[CveFinding] = Field(default_factory=list)
    remaining_notable: list[CveFinding] = Field(default_factory=list)
    errors: dict[str, str] = Field(default_factory=dict)


def format_date(epoch: int | None) -> str:
    if epoch is None:
        return "unknown"
    return datetime.datetime.fromtimestamp(epoch, tz=datetime.timezone.utc).strftime(
        "%Y-%m-%d"
    )


def normalize_drv_path(path: str) -> str:
    return path if path.startswith("/nix/store/") else f"/nix/store/{path}"


def tail_lines(text: str, count: int = 80) -> str:
    return "\n".join(text.splitlines()[-count:])


def wrap_details(
    body: str, summary: str, force: bool = False, threshold: int = 0
) -> str:
    if force or len(body.splitlines()) > threshold:
        return f"<details>\n<summary>{summary}</summary>\n\n{body}\n\n</details>\n"
    return body + "\n"


def fetch_github_commits(
    owner: str, repo: str, old_rev: str, new_rev: str
) -> tuple[int | None, list[CommitEntry]]:
    if not shutil.which("gh"):
        return None, []
    try:
        res = subprocess.run(
            [
                "gh",
                "api",
                f"repos/{owner}/{repo}/compare/{old_rev}...{new_rev}",
                "--jq",
                '{total_commits: .total_commits, commits: [.commits[:50][] | {sha: .sha[:8], message: (.commit.message | split("\\n")[0])}]}',
            ],
            capture_output=True,
            text=True,
            timeout=30,
            check=False,
        )
    except (OSError, subprocess.SubprocessError):
        return None, []
    if res.returncode != 0:
        return None, []
    try:
        data = json.loads(res.stdout)
        return data.get("total_commits"), [
            CommitEntry.model_validate(c) for c in data.get("commits", [])
        ]
    except (json.JSONDecodeError, ValueError):
        return None, []


def pin_identity(entry: dict) -> str | None:
    return entry.get("rev") or entry.get("narHash")


def diff_locks(
    old_lock: dict, new_lock: dict, fetch_commits: bool = True
) -> list[PinMove]:
    old_pins = {
        k: v
        for k, v in old_lock.items()
        if not k.startswith("$") and isinstance(v, dict)
    }
    new_pins = {
        k: v
        for k, v in new_lock.items()
        if not k.startswith("$") and isinstance(v, dict)
    }

    moved: list[PinMove] = []
    commit_tasks: list[tuple[int, str, str, str, str]] = []
    for name in sorted(set(old_pins) | set(new_pins)):
        old_entry = old_pins.get(name)
        new_entry = new_pins.get(name)

        if old_entry is None:
            moved.append(
                PinMove(
                    name=name,
                    change="added",
                    type=new_entry.get("type"),
                    new_rev=pin_identity(new_entry),
                    new_date=format_date(new_entry.get("lastModified")),
                    compare_url=new_entry.get("url"),
                )
            )
            continue

        if new_entry is None:
            moved.append(
                PinMove(
                    name=name,
                    change="removed",
                    type=old_entry.get("type"),
                    old_rev=pin_identity(old_entry),
                    old_date=format_date(old_entry.get("lastModified")),
                    compare_url=old_entry.get("url"),
                )
            )
            continue

        old_id, new_id = pin_identity(old_entry), pin_identity(new_entry)
        if old_id == new_id:
            continue

        pin_type = new_entry.get("type")
        compare_url = new_entry.get("url")

        if pin_type == "github" and old_entry.get("rev") and new_entry.get("rev"):
            owner, repo = new_entry["owner"], new_entry["repo"]
            compare_url = f"https://github.com/{owner}/{repo}/compare/{old_entry['rev']}...{new_entry['rev']}"
            if fetch_commits:
                commit_tasks.append(
                    (len(moved), owner, repo, old_entry["rev"], new_entry["rev"])
                )

        moved.append(
            PinMove(
                name=name,
                change="updated",
                type=pin_type,
                old_rev=old_id,
                old_date=format_date(old_entry.get("lastModified")),
                new_rev=new_id,
                new_date=format_date(new_entry.get("lastModified")),
                compare_url=compare_url,
            )
        )

    if commit_tasks:
        with ThreadPoolExecutor(max_workers=8) as pool:
            futures = {
                idx: pool.submit(fetch_github_commits, owner, repo, old_rev, new_rev)
                for idx, owner, repo, old_rev, new_rev in commit_tasks
            }
            for idx, fut in futures.items():
                total_commits, commits = fut.result()
                moved[idx] = moved[idx].model_copy(
                    update={"total_commits": total_commits, "commits": commits}
                )

    return moved


def render_pin_table(moved: list[PinMove]) -> str:
    if not moved:
        return "_No pins changed._\n"

    rows = []
    for pin in moved:
        old_cell = f"`{pin.old_rev[:8]}` ({pin.old_date})" if pin.old_rev else "—"
        new_cell = f"`{pin.new_rev[:8]}` ({pin.new_date})" if pin.new_rev else "—"
        if pin.change == "updated" and pin.compare_url and pin.type == "github":
            label = (
                f"{pin.total_commits} commits"
                if pin.total_commits is not None
                else "compare"
            )
            diff_cell = f"[{label}]({pin.compare_url})"
        elif pin.compare_url:
            diff_cell = f"[link]({pin.compare_url})"
        else:
            diff_cell = pin.change
        rows.append([f"`{pin.name}`", old_cell, new_cell, diff_cell])

    return (
        tabulate(rows, headers=["Pin", "Old", "New", "Diff"], tablefmt="github") + "\n"
    )


def is_meaningful_version_name(name: str | None) -> bool:
    return bool(name) and not name.endswith(SOURCE_SUFFIXES)


def format_versions(versions: list[dict]) -> str:
    parts = []
    for v in versions:
        kind = v.get("kind")
        if kind == "changed":
            old_name = (v.get("old") or {}).get("name") or "?"
            new_name = (v.get("new") or {}).get("name") or "?"
            if is_meaningful_version_name(old_name) or is_meaningful_version_name(
                new_name
            ):
                parts.append(f"{old_name} -> {new_name}")
        elif kind in ("added", "removed", "amount_changed"):
            name = (v.get("version") or {}).get("name")
            if not is_meaningful_version_name(name):
                continue
            if kind == "added":
                parts.append(f"+{name}")
            elif kind == "removed":
                parts.append(f"-{name}")
            else:
                parts.append(f"{name} x{v.get('old_amount')} -> x{v.get('new_amount')}")
    return ", ".join(parts)


def normalize_dix_diffs(diffs: list[dict]) -> list[tuple[str, str, str]]:
    seen: set[tuple[str, str, str]] = set()
    for entry in diffs:
        if entry.get("kind") != "version":
            continue
        if entry.get("name", "").startswith("nixos-system-"):
            continue
        formatted = format_versions(entry.get("versions", []))
        if formatted:
            seen.add((entry["name"], entry.get("status", "Changed"), formatted))
    return sorted(seen)


def split_host_diffs(
    host_diffs: dict[str, list[tuple[str, str, str]]],
) -> tuple[
    list[tuple[str, str, str]],
    list[tuple[tuple[str, ...], list[tuple[str, str, str]]]],
    dict[str, list[tuple[str, str, str]]],
]:
    host_count = len(host_diffs)
    by_entry: dict[tuple[str, str, str], set[str]] = {}
    for host, entries in host_diffs.items():
        for entry in entries:
            by_entry.setdefault(entry, set()).add(host)

    shared_all: list[tuple[str, str, str]] = []
    subsets: dict[tuple[str, ...], list[tuple[str, str, str]]] = {}
    host_only: dict[str, list[tuple[str, str, str]]] = {
        host: [] for host in sorted(host_diffs)
    }

    for entry, entry_hosts in by_entry.items():
        if host_count >= 2 and len(entry_hosts) == host_count:
            shared_all.append(entry)
        elif len(entry_hosts) >= 2:
            group = tuple(sorted(entry_hosts))
            subsets.setdefault(group, []).append(entry)
        else:
            host_only[next(iter(entry_hosts))].append(entry)

    shared_subsets = [
        (group, sorted(entries))
        for group, entries in sorted(
            subsets.items(), key=lambda item: (-len(item[0]), item[0])
        )
    ]
    return (
        sorted(shared_all),
        shared_subsets,
        {host: sorted(entries) for host, entries in host_only.items()},
    )


def render_diff_lines(entries: list[tuple[str, str, str]]) -> str:
    return "\n".join(
        f"- `{STATUS_SYMBOLS.get(status, '~')}` **{name}**: `{versions}`"
        for name, status, versions in entries
    )


def _run_dix_diff(
    dix_bin: str, old_drv: str, new_drv: str
) -> tuple[list[tuple[str, str, str]] | None, str | None]:
    res = subprocess.run(
        [dix_bin, "diff", "--output=json", old_drv, new_drv],
        capture_output=True,
        text=True,
        check=False,
    )
    if res.returncode != 0:
        return None, (res.stderr or res.stdout or "dix failed").strip()
    try:
        return normalize_dix_diffs(json.loads(res.stdout).get("diffs", [])), None
    except json.JSONDecodeError as exc:
        return None, f"invalid dix JSON output: {exc}"


def build_dix_diff(hosts: dict, dix_bin: str) -> str:
    host_diffs: dict[str, list[tuple[str, str, str]]] = {}
    errors: dict[str, str] = {}
    diff_tasks: list[tuple[str, str, str]] = []

    for host in sorted(hosts):
        info = hosts[host]
        old_drv, new_drv = info.get("old_drv"), info.get("new_drv")
        if info.get("error"):
            errors[host] = info["error"]
            continue
        if not old_drv or not new_drv:
            errors[host] = "missing old or new derivation path"
            continue
        if old_drv == new_drv:
            host_diffs[host] = []
            continue
        diff_tasks.append((host, old_drv, new_drv))

    if diff_tasks:
        with ThreadPoolExecutor(max_workers=4) as pool:
            futures = {
                host: pool.submit(_run_dix_diff, dix_bin, old_drv, new_drv)
                for host, old_drv, new_drv in diff_tasks
            }
            for host, fut in futures.items():
                diff_entries, err = fut.result()
                if err is not None:
                    errors[host] = err
                else:
                    host_diffs[host] = diff_entries or []

    shared, shared_subsets, host_only = split_host_diffs(host_diffs)
    sections = ["### Shared across all hosts", ""]

    if len(host_diffs) < 2:
        sections.extend(
            ["_Fewer than two hosts evaluated; all diffs are listed below._", ""]
        )
    elif not shared:
        sections.extend(["_No shared package changes across all evaluated hosts._", ""])
    else:
        sections.append(
            wrap_details(
                render_diff_lines(shared),
                f"Show {len(shared)} shared changes",
                threshold=10,
            ).rstrip()
        )
        sections.append("")

    if shared_subsets:
        sections.extend(["### Shared across multiple hosts", ""])
        for group, entries in shared_subsets:
            heading = ", ".join(f"`{h}`" for h in group)
            sections.extend([f"#### {heading}", ""])
            sections.append(
                wrap_details(
                    render_diff_lines(entries),
                    f"Show {len(entries)} shared changes",
                    threshold=8,
                ).rstrip()
                + "\n"
            )

    sections.extend(["### Host-only changes", ""])
    empty_hosts: list[str] = []
    for host in sorted(hosts):
        if host in errors:
            sections.extend([f"#### `{host}`", ""])
            sections.append(
                wrap_details(
                    f"```\n{errors[host]}\n```", "Evaluation/diff error", force=True
                )
            )
            continue
        entries = host_only.get(host, [])
        if not entries:
            empty_hosts.append(host)
            continue
        sections.extend([f"#### `{host}`", ""])
        sections.append(
            wrap_details(
                render_diff_lines(entries),
                f"Show {len(entries)} host-only changes",
                threshold=8,
            ).rstrip()
            + "\n"
        )
    if empty_hosts:
        names = ", ".join(f"`{h}`" for h in empty_hosts)
        sections.append(f"_No host-only changes: {names}._\n")

    return "\n".join(sections).rstrip() + "\n"


def is_trivial_derivation(meta: dict) -> bool:
    if meta.get("system") == "builtin":
        return True
    sa = meta.get("structuredAttrs") or {}
    if sa.get("preferLocalBuild") is True or sa.get("allowSubstitutes") is False:
        return True
    env = meta.get("env") or {}
    return env.get("preferLocalBuild") == "1" or env.get("allowSubstitutes") == ""


def parse_dry_run(stderr: str) -> tuple[str, list[str]]:
    match = FETCH_RE.search(stderr)
    if match:
        count = match.group(1) or "1"
        download = match.group(2).removesuffix(" download").strip()
        fetched = f"{count} ({download})"
    else:
        fetched = "0"
    drvs = []
    in_build = False
    for line in stderr.splitlines():
        stripped = line.strip()
        if stripped.startswith("these ") and "will be built" in stripped:
            in_build = True
        elif stripped.startswith("these ") and "will be fetched" in stripped:
            in_build = False
        elif (
            in_build
            and stripped.startswith("/nix/store/")
            and stripped.endswith(".drv")
        ):
            drvs.append(stripped)
    return fetched, drvs


def show_derivations(drvs: list[str]) -> dict[str, dict]:
    result: dict[str, dict] = {}
    for i in range(0, len(drvs), 200):
        res = subprocess.run(
            ["nix", "derivation", "show", *drvs[i : i + 200]],
            capture_output=True,
            text=True,
            check=True,
        )
        parsed = json.loads(res.stdout)
        for key, meta in parsed.get("derivations", parsed).items():
            result[normalize_drv_path(key)] = meta
    return result


def _eval_single_host(host: str) -> dict:
    res = subprocess.run(
        [
            "nix",
            "eval",
            "--json",
            "-f",
            ".",
            "--apply",
            "c: { drv = c.config.system.build.toplevel.drvPath; system = c.pkgs.stdenv.hostPlatform.system; }",
            f"nixosConfigurations.{host}",
        ],
        capture_output=True,
        text=True,
        check=False,
    )
    if res.returncode != 0:
        return {"drv": None, "system": None, "error": tail_lines(res.stderr, 40)}
    try:
        data = json.loads(res.stdout)
        return {
            "drv": data.get("drv"),
            "system": data.get("system"),
            "error": None,
        }
    except json.JSONDecodeError as exc:
        return {"drv": None, "system": None, "error": f"invalid eval JSON: {exc}"}


def drv_input_drvs(meta: dict) -> dict | list:
    inputs = meta.get("inputs")
    if isinstance(inputs, dict) and isinstance(inputs.get("drvs"), (dict, list)):
        return inputs["drvs"]
    raw = meta.get("inputDrvs")
    return raw if isinstance(raw, (dict, list)) else {}


def drv_outputs(drv: str, meta: dict) -> list[str]:
    outputs = sorted(
        normalize_drv_path(o["path"])
        for o in meta.get("outputs", {}).values()
        if isinstance(o, dict) and o.get("path")
    )
    if outputs:
        return outputs
    res = subprocess.run(
        ["nix-store", "--query", "--outputs", drv],
        capture_output=True,
        text=True,
        check=False,
    )
    if res.returncode != 0:
        return []
    return sorted(line.strip() for line in res.stdout.splitlines() if line.strip())


def eval_hosts(hosts: list[str], max_workers: int = 3) -> dict[str, dict]:
    ordered = sorted(hosts)
    if not ordered:
        return {}
    results = {ordered[0]: _eval_single_host(ordered[0])}
    if len(ordered) == 1:
        return results
    with ThreadPoolExecutor(max_workers=max(1, max_workers)) as pool:
        futures = {host: pool.submit(_eval_single_host, host) for host in ordered[1:]}
        for host, fut in futures.items():
            results[host] = fut.result()
    return results


def _dry_run_host(new_drv: str) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        ["nix", "build", "--dry-run", f"{new_drv}^*"],
        capture_output=True,
        text=True,
        check=False,
    )


def _collect_weather_with_meta(hosts: dict) -> tuple[WeatherReport, dict[str, dict]]:
    host_weather: dict[str, HostWeather] = {}
    by_arch: dict[str, dict[str, UncachedDrv]] = {}
    dry_run_targets: dict[str, tuple[str, str | None]] = {}

    for host in sorted(hosts):
        info = hosts[host]
        new_drv = info.get("new_drv")
        if info.get("error") or not new_drv:
            host_weather[host] = HostWeather(
                system=info.get("system"),
                error=info.get("error") or "missing new derivation path",
            )
            continue
        dry_run_targets[host] = (new_drv, info.get("system"))

    dry_run_results: dict[str, subprocess.CompletedProcess[str]] = {}
    if dry_run_targets:
        with ThreadPoolExecutor(max_workers=4) as pool:
            futures = {
                host: pool.submit(_dry_run_host, new_drv)
                for host, (new_drv, _) in dry_run_targets.items()
            }
            for host, fut in futures.items():
                dry_run_results[host] = fut.result()

    parsed_by_host: dict[str, tuple[str, list[str]]] = {}
    unique_drvs: set[str] = set()
    for host, (new_drv, known_system) in sorted(dry_run_targets.items()):
        if not known_system:
            unique_drvs.add(normalize_drv_path(new_drv))
        res = dry_run_results[host]
        if res.returncode != 0:
            host_weather[host] = HostWeather(
                system=known_system,
                error=(res.stderr or res.stdout or "dry-run failed").strip(),
            )
            continue
        fetched_summary, build_drvs = parse_dry_run(res.stderr)
        parsed_by_host[host] = (fetched_summary, build_drvs)
        for drv_path in build_drvs:
            unique_drvs.add(normalize_drv_path(drv_path))

    drv_meta = show_derivations(sorted(unique_drvs)) if unique_drvs else {}

    for host, (fetched_summary, build_drvs) in sorted(parsed_by_host.items()):
        new_drv, known_system = dry_run_targets[host]
        top_meta = drv_meta.get(normalize_drv_path(new_drv), {})
        host_system = known_system or top_meta.get("system")
        trivial_count = 0
        uncached: list[UncachedDrv] = []
        for drv_path in build_drvs:
            norm_path = normalize_drv_path(drv_path)
            meta = drv_meta.get(norm_path)
            if not meta:
                continue
            if is_trivial_derivation(meta):
                trivial_count += 1
                continue
            arch = meta.get("system", host_system)
            item = UncachedDrv(
                drv=norm_path, name=meta.get("name", norm_path), system=arch
            )
            uncached.append(item)
            bucket = by_arch.setdefault(arch or "unknown", {})
            existing = bucket.get(norm_path)
            if existing:
                if host not in existing.hosts:
                    existing.hosts.append(host)
            else:
                bucket[norm_path] = item.model_copy(update={"hosts": [host]})

        host_weather[host] = HostWeather(
            system=host_system,
            fetched_summary=fetched_summary,
            trivial_local_count=trivial_count,
            uncached=uncached,
        )

    uncached_by_arch = {
        arch: sorted(items.values(), key=lambda x: (x.name, x.drv))
        for arch, items in sorted(by_arch.items())
    }
    return (
        WeatherReport(hosts=host_weather, uncached_by_arch=uncached_by_arch),
        drv_meta,
    )


def collect_weather(hosts: dict) -> WeatherReport:
    weather, _ = _collect_weather_with_meta(hosts)
    return weather


def plan_build_shards(
    weather: WeatherReport,
    drv_meta: dict[str, dict],
    max_shards_by_arch: dict[str, int] | None = None,
) -> tuple[ShardPlan, list[dict]]:
    max_shards = (
        max_shards_by_arch
        if max_shards_by_arch is not None
        else {"x86_64-linux": 6, "aarch64-linux": 3}
    )
    runner_by_arch = {
        "x86_64-linux": "ubuntu-latest",
        "aarch64-linux": "ubuntu-24.04-arm",
    }

    shards: dict[str, BuildShard] = {}
    matrix_include: list[dict] = []

    for arch, items in sorted(weather.uncached_by_arch.items()):
        if not items or arch not in runner_by_arch:
            continue
        runner = runner_by_arch[arch]
        in_arch = {item.drv for item in items}
        parent = {drv: drv for drv in in_arch}

        def find(x: str, p: dict[str, str] = parent) -> str:
            while p[x] != x:
                p[x] = p[p[x]]
                x = p[x]
            return x

        def union(a: str, b: str, p: dict[str, str] = parent) -> None:
            ra, rb = find(a, p), find(b, p)
            if ra != rb:
                p[ra] = rb

        for drv in in_arch:
            stack = [drv]
            visited = {drv}
            while stack:
                cur = stack.pop()
                input_drvs = drv_input_drvs(drv_meta.get(cur, {}))
                for raw_dep in input_drvs:
                    dep = normalize_drv_path(raw_dep)
                    if dep in visited:
                        continue
                    visited.add(dep)
                    if dep in in_arch:
                        union(drv, dep)
                    if dep in drv_meta:
                        stack.append(dep)

        def drv_weight(drv: str) -> int:
            return max(1, len(drv_input_drvs(drv_meta.get(drv, {}))))

        comp_map: dict[str, list[UncachedDrv]] = {}
        for item in items:
            comp_map.setdefault(find(item.drv), []).append(item)

        components = sorted(
            (sorted(comp, key=lambda x: (x.name, x.drv)) for comp in comp_map.values()),
            key=lambda comp: (
                -sum(drv_weight(t.drv) for t in comp),
                -len(comp),
                comp[0].name,
            ),
        )
        num_shards = min(max_shards.get(arch, 2), len(components))
        buckets: list[list[UncachedDrv]] = [[] for _ in range(num_shards)]
        bucket_weights = [0] * num_shards
        for comp in components:
            comp_weight = sum(drv_weight(t.drv) for t in comp)
            target_idx = min(
                range(num_shards),
                key=lambda i: (bucket_weights[i], len(buckets[i]), i),
            )
            buckets[target_idx].extend(comp)
            bucket_weights[target_idx] += comp_weight

        for idx, bucket in enumerate(buckets):
            if not bucket:
                continue
            shard_id = f"{arch}-{idx}"
            shards[shard_id] = BuildShard(
                id=shard_id,
                arch=arch,
                runner=runner,
                mode="shard",
                hosts=sorted({h for t in bucket for h in t.hosts}),
                targets=sorted(bucket, key=lambda x: (x.name, x.drv)),
            )
            matrix_include.append(
                {"id": shard_id, "arch": arch, "runner": runner, "mode": "shard"}
            )

    checks_id = "x86_64-linux-checks"
    shards[checks_id] = BuildShard(
        id=checks_id,
        arch="x86_64-linux",
        runner="ubuntu-latest",
        mode="checks",
    )
    matrix_include.append(
        {
            "id": checks_id,
            "arch": "x86_64-linux",
            "runner": "ubuntu-latest",
            "mode": "checks",
        }
    )
    return ShardPlan(shards=shards), matrix_include


def merge_weather_and_builds(
    weather: WeatherReport, build_results: list[BuildResult]
) -> WeatherAndBuilds:
    passed_map: dict[tuple[str, str], BuildItem] = {}
    failed_map: dict[tuple[str, str, str], BuildFailure] = {}
    checked_arches = sorted({res.arch for res in build_results if res.arch})
    for res in build_results:
        for item in res.passed:
            passed_map[(res.arch, item.drv)] = item.model_copy(
                update={"arch": res.arch}
            )
        for item in res.failed:
            failed_map[(res.arch, item.drv, item.name)] = item.model_copy(
                update={"arch": res.arch}
            )
    return WeatherAndBuilds(
        hosts=weather.hosts,
        uncached_by_arch=weather.uncached_by_arch,
        builds=MergedBuilds(
            checked_arches=checked_arches,
            passed=sorted(passed_map.values(), key=lambda x: x.name),
            failed=sorted(failed_map.values(), key=lambda x: x.name),
        ),
    )


def render_weather_md(merged: WeatherAndBuilds) -> str:
    failed_by_host: dict[str, int] = {}
    for item in merged.builds.failed:
        for host in item.hosts:
            failed_by_host[host] = failed_by_host.get(host, 0) + 1

    rows = []
    for host, info in sorted(merged.hosts.items()):
        arch = info.system or "—"
        if info.error:
            rows.append([f"`{host}`", f"`{arch}`", "—", "—", "—", "❌ eval failed"])
            continue
        fail_count = failed_by_host.get(host, 0)
        if fail_count:
            status = f"❌ {fail_count} failure{'s' if fail_count != 1 else ''}"
        elif info.uncached and info.system not in merged.builds.checked_arches:
            status = "⚠️ untested/timed out"
        else:
            status = "✅ ok"
        rows.append(
            [
                f"`{host}`",
                f"`{arch}`",
                info.fetched_summary or "0",
                info.trivial_local_count,
                len(info.uncached),
                status,
            ]
        )

    out = [
        tabulate(
            rows,
            headers=[
                "Host",
                "Arch",
                "Cached",
                "Trivial",
                "Uncached",
                "Status",
            ],
            tablefmt="github",
        )
    ]

    if merged.builds.failed:
        out.append("\n### Failed uncached builds\n")
        for item in merged.builds.failed:
            affected = ", ".join(f"`{h}`" for h in item.hosts)
            out.append(f"- **{item.name}** (`{item.arch or '?'}`, hosts: {affected})")
            out.append(
                wrap_details(
                    f"```\n{item.log_tail or '_No log available._'}\n```",
                    "Build log tail",
                    force=True,
                )
            )
            if item.unfinished:
                unfinished_lines = "\n".join(
                    f"- `{u.name}` — `{u.drv}`" for u in item.unfinished
                )
                out.append(
                    wrap_details(
                        unfinished_lines,
                        f"Show {len(item.unfinished)} unfinished targets",
                        force=True,
                    )
                )
                retry_args = " ".join(f"'{u.drv}^*'" for u in item.unfinished)
                out.append(
                    wrap_details(
                        f"```sh\nnix build --no-link --keep-going {retry_args}\n```",
                        "Retry command",
                        force=True,
                    )
                )

    if merged.builds.passed:
        pass_body = "\n".join(
            f"- `{item.name}` (`{item.arch or '?'}`)" for item in merged.builds.passed
        )
        out.append("")
        out.append(
            wrap_details(
                pass_body,
                f"Show {len(merged.builds.passed)} passed uncached builds",
                force=True,
            ).rstrip()
        )

    return "\n".join(out).rstrip() + "\n"


def scan_with_nixploit(nixploit_bin: str, drv: str) -> tuple[list[dict], str | None]:
    res = subprocess.run(
        [nixploit_bin, "scan", "--build-deps", drv, "--json"],
        capture_output=True,
        text=True,
        check=False,
    )
    if res.returncode not in (0, 1):
        return [], tail_lines(res.stderr or res.stdout or f"exit {res.returncode}", 20)
    try:
        return json.loads(res.stdout).get("affected", []), None
    except json.JSONDecodeError as exc:
        return [], f"invalid nixploit JSON: {exc}"


def to_cve_finding(raw: dict) -> CveFinding:
    cvss = raw.get("cvss")
    return CveFinding(
        id=str(raw.get("id", "unknown")),
        package=str(raw.get("package", "unknown")),
        version=str(raw.get("version", "")),
        cvss=cvss.get("base_score") if isinstance(cvss, dict) else None,
        known_exploited=bool(raw.get("known_exploited")),
        description=str(raw.get("description", ""))[:240],
    )


def sort_findings(items: list[CveFinding]) -> list[CveFinding]:
    return sorted(
        items,
        key=lambda x: (
            not x.known_exploited,
            -(x.cvss if x.cvss is not None else -1.0),
            x.id,
            x.package,
            x.version,
        ),
    )


def diff_nixploit_findings(
    host_scans: dict[str, tuple[list[dict], list[dict]]],
) -> NixploitReport:
    fixed_map: dict[tuple[str, str, str], CveFinding] = {}
    new_map: dict[tuple[str, str, str], CveFinding] = {}
    remaining_map: dict[tuple[str, str, str], CveFinding] = {}

    def record(
        bucket: dict[tuple[str, str, str], CveFinding], item: CveFinding, host: str
    ) -> None:
        key = (item.id, item.package, item.version)
        existing = bucket.get(key)
        if existing:
            if host not in existing.hosts:
                existing.hosts.append(host)
        else:
            bucket[key] = item.model_copy(update={"hosts": [host]})

    for host, (old_raw, new_raw) in sorted(host_scans.items()):
        old_items = {
            (s.id, s.package, s.version): s for s in map(to_cve_finding, old_raw)
        }
        new_items = {
            (s.id, s.package, s.version): s for s in map(to_cve_finding, new_raw)
        }
        for key in set(old_items) - set(new_items):
            record(fixed_map, old_items[key], host)
        for key in set(new_items) - set(old_items):
            record(new_map, new_items[key], host)
        for item in new_items.values():
            if item.known_exploited or (item.cvss is not None and item.cvss >= 7.0):
                record(remaining_map, item, host)

    for bucket in (fixed_map, new_map, remaining_map):
        for item in bucket.values():
            item.hosts.sort()

    return NixploitReport(
        scanned_hosts=len(host_scans),
        fixed=sort_findings(list(fixed_map.values())),
        introduced=sort_findings(list(new_map.values())),
        remaining_notable=sort_findings(list(remaining_map.values())),
    )


def render_cve_table(
    items: list[CveFinding], summary: str, always_collapse: bool
) -> str:
    rows = [
        [
            f"`{item.id}`",
            f"`{item.package}` `{item.version}`".strip(),
            f"{item.cvss:.1f}" if item.cvss is not None else "—",
            "yes" if item.known_exploited else "",
            ", ".join(f"`{h}`" for h in item.hosts),
        ]
        for item in items
    ]
    body = tabulate(
        rows, headers=["CVE", "Package", "Score", "KEV", "Hosts"], tablefmt="github"
    )
    return wrap_details(body, summary, force=always_collapse, threshold=16)


def render_nixploit_md(report: NixploitReport) -> str:
    parts = [
        f"Scanned {report.scanned_hosts} host(s): "
        f"**{len(report.fixed)}** fixed, **{len(report.introduced)}** new, "
        f"**{len(report.remaining_notable)}** remaining KEV/High+."
    ]

    if report.fixed:
        parts.extend(
            [
                "\n### Fixed CVEs\n",
                render_cve_table(
                    report.fixed, f"Show {len(report.fixed)} fixed CVEs", False
                ).rstrip(),
            ]
        )
    if report.introduced:
        parts.extend(
            [
                "\n### New CVEs\n",
                render_cve_table(
                    report.introduced, f"Show {len(report.introduced)} new CVEs", False
                ).rstrip(),
            ]
        )
    if report.remaining_notable:
        parts.extend(
            [
                "\n### Remaining KEV / High+ CVEs\n",
                render_cve_table(
                    report.remaining_notable,
                    f"Show {len(report.remaining_notable)} remaining KEV/High+ CVEs",
                    True,
                ).rstrip(),
            ]
        )
    if report.errors:
        names = ", ".join(f"`{h}`" for h in sorted(report.errors))
        body = "\n\n".join(
            f"**`{host}`**\n\n```\n{err}\n```"
            for host, err in sorted(report.errors.items())
        )
        parts.append(
            "\n"
            + wrap_details(
                body,
                f"Scan errors ({len(report.errors)} host(s): {names})",
                force=True,
            ).rstrip()
        )

    return "\n".join(parts).rstrip() + "\n"


def collect_nixploit_diff(hosts: dict, nixploit_bin: str) -> NixploitReport:
    host_scans: dict[str, tuple[list[dict], list[dict]]] = {}
    errors: dict[str, str] = {}
    scan_pairs: list[tuple[str, str, str]] = []

    for host in sorted(hosts):
        info = hosts[host]
        old_drv, new_drv = info.get("old_drv"), info.get("new_drv")
        if info.get("error") or not old_drv or not new_drv:
            continue
        scan_pairs.append((host, old_drv, new_drv))

    if scan_pairs:
        with ThreadPoolExecutor(max_workers=4) as pool:
            futures = {
                host: (
                    pool.submit(scan_with_nixploit, nixploit_bin, old_drv),
                    pool.submit(scan_with_nixploit, nixploit_bin, new_drv),
                )
                for host, old_drv, new_drv in scan_pairs
            }
            for host, (old_fut, new_fut) in futures.items():
                old_findings, old_err = old_fut.result()
                new_findings, new_err = new_fut.result()
                if old_err:
                    errors[host] = f"old closure scan failed: {old_err}"
                elif new_err:
                    errors[host] = f"new closure scan failed: {new_err}"
                else:
                    host_scans[host] = (old_findings, new_findings)

    report = diff_nixploit_findings(host_scans)
    report.errors = errors
    return report


@click.group()
def cli() -> None:
    pass


def _write_analysis(
    old_lock: Path,
    new_lock: Path,
    hosts: dict,
    dix: str,
    nixploit: str | None,
    out_dir: Path,
) -> None:
    old_data = json.loads(old_lock.read_text())
    new_data = json.loads(new_lock.read_text())
    moved = diff_locks(old_data, new_data, fetch_commits=True)
    eval_errors = {
        host: info["error"] for host, info in sorted(hosts.items()) if info.get("error")
    }
    changes = PinChanges(
        llm_agents_rev=new_data.get("llm-agents", {}).get("rev"),
        moved_pins=moved,
        eval_errors=eval_errors,
    )

    out_dir.mkdir(parents=True, exist_ok=True)
    (out_dir / "pin-table.md").write_text(render_pin_table(moved))
    (out_dir / "pin-changes.json").write_text(changes.model_dump_json(indent=2) + "\n")
    (out_dir / "dix-diff.md").write_text(build_dix_diff(hosts, dix))

    if nixploit:
        cve_report = collect_nixploit_diff(hosts, nixploit)
        (out_dir / "nixploit.json").write_text(
            cve_report.model_dump_json(indent=2) + "\n"
        )
        (out_dir / "nixploit.md").write_text(render_nixploit_md(cve_report))
    else:
        (out_dir / "nixploit.json").write_text("{}\n")
        (out_dir / "nixploit.md").write_text("_Security scan skipped._\n")


def _discover_hosts() -> list[str]:
    res = subprocess.run(
        [
            "nix",
            "eval",
            "--json",
            "-f",
            ".",
            "--apply",
            "builtins.attrNames",
            "nixosConfigurations",
        ],
        capture_output=True,
        text=True,
        check=True,
    )
    return json.loads(res.stdout)


@cli.command("eval-hosts")
@click.option("--out", type=click.Path(path_type=Path), required=True)
@click.option("--eval-jobs", type=int, default=3, show_default=True)
def eval_hosts_cmd(out: Path, eval_jobs: int) -> None:
    results = eval_hosts(_discover_hosts(), max_workers=eval_jobs)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(results, indent=2) + "\n")


@cli.command()
@click.option("--out-dir", type=click.Path(path_type=Path), required=True)
@click.option("--eval-jobs", type=int, default=3, show_default=True)
def plan(out_dir: Path, eval_jobs: int) -> None:
    raw_hosts = eval_hosts(_discover_hosts(), max_workers=eval_jobs)
    new_hosts = {
        host: {
            "new_drv": info.get("drv"),
            "system": info.get("system"),
            "error": info.get("error"),
        }
        for host, info in sorted(raw_hosts.items())
    }
    weather, drv_meta = _collect_weather_with_meta(new_hosts)
    shard_plan, matrix_include = plan_build_shards(weather, drv_meta)

    out_dir.mkdir(parents=True, exist_ok=True)
    (out_dir / "new-hosts.json").write_text(json.dumps(new_hosts, indent=2) + "\n")
    (out_dir / "weather.json").write_text(weather.model_dump_json(indent=2) + "\n")
    (out_dir / "shards.json").write_text(shard_plan.model_dump_json(indent=2) + "\n")
    (out_dir / "matrix.json").write_text(
        json.dumps({"include": matrix_include}, indent=2) + "\n"
    )


@cli.command()
@click.option("--old-lock", type=click.Path(exists=True, path_type=Path), required=True)
@click.option("--new-lock", type=click.Path(exists=True, path_type=Path), required=True)
@click.option(
    "--hosts-json", type=click.Path(exists=True, path_type=Path), required=True
)
@click.option("--dix", type=str, required=True)
@click.option("--nixploit", type=str, default=None)
@click.option("--out-dir", type=click.Path(path_type=Path), required=True)
def analyze(
    old_lock: Path,
    new_lock: Path,
    hosts_json: Path,
    dix: str,
    nixploit: str | None,
    out_dir: Path,
) -> None:
    hosts = json.loads(hosts_json.read_text())
    _write_analysis(old_lock, new_lock, hosts, dix, nixploit, out_dir)


@cli.command()
@click.option("--old-lock", type=click.Path(exists=True, path_type=Path), required=True)
@click.option("--new-lock", type=click.Path(exists=True, path_type=Path), required=True)
@click.option(
    "--hosts-json", type=click.Path(exists=True, path_type=Path), required=True
)
@click.option("--dix", type=str, required=True)
@click.option("--nixploit", type=str, default=None)
@click.option("--out-dir", type=click.Path(path_type=Path), required=True)
def report(
    old_lock: Path,
    new_lock: Path,
    hosts_json: Path,
    dix: str,
    nixploit: str | None,
    out_dir: Path,
) -> None:
    hosts = json.loads(hosts_json.read_text())
    weather = collect_weather(hosts)
    _write_analysis(old_lock, new_lock, hosts, dix, nixploit, out_dir)
    (out_dir / "weather.json").write_text(weather.model_dump_json(indent=2) + "\n")


def _eval_checks(arch: str) -> tuple[list[UncachedDrv], list[BuildFailure]]:
    targets: list[UncachedDrv] = []
    failed: list[BuildFailure] = []
    bulk = subprocess.run(
        [
            "nix",
            "eval",
            "--json",
            "-f",
            ".",
            "--apply",
            "c: builtins.mapAttrs (_: v: v.drvPath) c",
            f"checks.{arch}",
        ],
        capture_output=True,
        text=True,
        check=False,
    )
    if bulk.returncode == 0:
        for name, drv in sorted(json.loads(bulk.stdout).items()):
            targets.append(
                UncachedDrv(
                    drv=drv,
                    name=f"check:{name}",
                    system=arch,
                    hosts=[f"checks.{arch}"],
                )
            )
        return targets, failed

    names_res = subprocess.run(
        [
            "nix",
            "eval",
            "--json",
            "-f",
            ".",
            "--apply",
            "builtins.attrNames",
            f"checks.{arch}",
        ],
        capture_output=True,
        text=True,
        check=False,
    )
    if names_res.returncode != 0:
        failed.append(
            BuildFailure(
                name=f"check:checks.{arch}",
                drv="eval-error",
                hosts=[f"checks.{arch}"],
                log_tail=tail_lines(names_res.stderr or names_res.stdout, 80),
            )
        )
        return targets, failed

    for name in json.loads(names_res.stdout):
        ev = subprocess.run(
            [
                "nix",
                "eval",
                "--raw",
                "-f",
                ".",
                f"checks.{arch}.{name}.drvPath",
            ],
            capture_output=True,
            text=True,
            check=False,
        )
        if ev.returncode != 0:
            failed.append(
                BuildFailure(
                    name=f"check:{name}",
                    drv="eval-error",
                    hosts=[f"checks.{arch}"],
                    log_tail=tail_lines(ev.stderr or ev.stdout, 80),
                )
            )
        else:
            targets.append(
                UncachedDrv(
                    drv=ev.stdout.strip(),
                    name=f"check:{name}",
                    system=arch,
                    hosts=[f"checks.{arch}"],
                )
            )
    return targets, failed


@cli.command("check-builds")
@click.option(
    "--shards-json", type=click.Path(exists=True, path_type=Path), default=None
)
@click.option("--shard-id", type=str, default=None)
@click.option(
    "--weather-json", type=click.Path(exists=True, path_type=Path), default=None
)
@click.option("--arch", type=str, default=None)
@click.option("--out", type=click.Path(path_type=Path), required=True)
@click.option("--include-checks", is_flag=True, default=False)
@click.option("--rom", type=str, default=None)
@click.option("--build-timeout", type=int, default=None)
def check_builds(
    shards_json: Path | None,
    shard_id: str | None,
    weather_json: Path | None,
    arch: str | None,
    out: Path,
    include_checks: bool,
    rom: str | None,
    build_timeout: int | None,
) -> None:
    targets: list[UncachedDrv] = []
    passed: list[BuildItem] = []
    failed: list[BuildFailure] = []

    if shards_json is not None or shard_id is not None:
        if shards_json is None or not shard_id:
            raise click.UsageError("--shards-json and --shard-id must be set together")
        shard_plan = ShardPlan.model_validate_json(shards_json.read_text())
        shard = shard_plan.shards[shard_id]
        arch = shard.arch
        timeout_drv = f"timeout:{shard_id}"
        if shard.mode == "checks":
            check_targets, check_failed = _eval_checks(arch)
            targets.extend(check_targets)
            failed.extend(check_failed)
        else:
            eval_results = eval_hosts(shard.hosts, max_workers=3)
            failed_hosts: set[str] = set()
            for host, info in sorted(eval_results.items()):
                if info.get("error"):
                    failed_hosts.add(host)
                    failed.append(
                        BuildFailure(
                            name=f"eval:{host}",
                            drv=f"eval-error:{host}",
                            hosts=[host],
                            log_tail=info["error"],
                        )
                    )
            for target in shard.targets:
                if Path(target.drv).exists():
                    targets.append(target)
                elif not (set(target.hosts) & failed_hosts):
                    failed.append(
                        BuildFailure(
                            name=target.name,
                            drv=target.drv,
                            hosts=target.hosts,
                            log_tail=f"missing derivation in store after host eval: {target.drv}",
                        )
                    )
    else:
        if weather_json is None or not arch:
            raise click.UsageError(
                "pass either --shards-json/--shard-id or --weather-json/--arch"
            )
        timeout_drv = f"timeout:{arch}"
        weather = WeatherReport.model_validate_json(weather_json.read_text())
        host_names = [
            host
            for host, info in sorted(weather.hosts.items())
            if not info.error and info.system == arch
        ]
        eval_results = eval_hosts(host_names, max_workers=3)
        local_hosts = {
            host: {
                "system": arch,
                "new_drv": info.get("drv"),
                "error": info.get("error"),
            }
            for host, info in sorted(eval_results.items())
        }
        targets = collect_weather(local_hosts).uncached_by_arch.get(arch, [])
        if include_checks:
            check_targets, check_failed = _eval_checks(arch)
            targets.extend(check_targets)
            failed.extend(check_failed)

    out.parent.mkdir(parents=True, exist_ok=True)
    if not targets:
        out.write_text(
            BuildResult(arch=arch, total=len(failed), failed=failed).model_dump_json(
                indent=2
            )
            + "\n"
        )
        return

    build_args = [
        "nix",
        "build",
        "--no-link",
        "--keep-going",
        *(f"{t.drv}^*" for t in targets),
    ]
    timed_out = False
    if rom:
        nix_proc = subprocess.Popen(
            [*build_args[:2], "--log-format", "internal-json", *build_args[2:]],
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
        )
        rom_proc = subprocess.Popen(
            [rom, "--format=plain", "--icons=unicode", "--summary=full"],
            stdin=nix_proc.stdout,
        )
        if nix_proc.stdout is not None:
            nix_proc.stdout.close()
        try:
            nix_proc.wait(timeout=build_timeout)
        except subprocess.TimeoutExpired:
            timed_out = True
            nix_proc.terminate()
            try:
                nix_proc.wait(timeout=10)
            except subprocess.TimeoutExpired:
                nix_proc.kill()
                nix_proc.wait()
        try:
            rom_proc.wait(timeout=10)
        except subprocess.TimeoutExpired:
            rom_proc.terminate()
            try:
                rom_proc.wait(timeout=5)
            except subprocess.TimeoutExpired:
                rom_proc.kill()
                rom_proc.wait()
    else:
        try:
            subprocess.run(build_args, check=False, timeout=build_timeout)
        except subprocess.TimeoutExpired:
            timed_out = True

    meta_by_drv = show_derivations([t.drv for t in targets])
    unfinished: list[UncachedDrv] = []
    for target in targets:
        meta = meta_by_drv.get(normalize_drv_path(target.drv), {})
        outputs = drv_outputs(target.drv, meta)
        if outputs and all(Path(p).exists() for p in outputs):
            passed.append(
                BuildItem(
                    name=target.name,
                    drv=target.drv,
                    hosts=target.hosts,
                    outputs=outputs,
                )
            )
        else:
            unfinished.append(target)

    if timed_out and unfinished:
        unfinished_items = [
            BuildItem(
                name=target.name,
                drv=target.drv,
                hosts=target.hosts,
                arch=target.system,
            )
            for target in unfinished
        ]
        failed.append(
            BuildFailure(
                name=f"build-timeout ({len(unfinished)} unfinished)",
                drv=timeout_drv,
                hosts=sorted({h for t in unfinished for h in t.hosts}),
                log_tail=(
                    f"Build timed out after {build_timeout}s; "
                    f"{len(passed)}/{len(targets)} targets built."
                ),
                unfinished=unfinished_items,
            )
        )
    else:
        for target in unfinished:
            log_res = subprocess.run(
                ["nix", "log", target.drv],
                capture_output=True,
                text=True,
                check=False,
            )
            if log_res.returncode == 0 and log_res.stdout.strip():
                log_text = tail_lines(log_res.stdout, 80)
            else:
                retry = subprocess.run(
                    ["nix", "build", "--no-link", f"{target.drv}^*"],
                    capture_output=True,
                    text=True,
                    check=False,
                )
                log_text = tail_lines(retry.stderr or retry.stdout, 80)
            failed.append(
                BuildFailure(
                    name=target.name,
                    drv=target.drv,
                    hosts=target.hosts,
                    log_tail=log_text,
                )
            )

    out.write_text(
        BuildResult(
            arch=arch, total=len(targets), passed=passed, failed=failed
        ).model_dump_json(indent=2)
        + "\n"
    )


@cli.command("render-weather")
@click.option(
    "--weather-json", type=click.Path(exists=True, path_type=Path), required=True
)
@click.option(
    "--build-results",
    type=click.Path(path_type=Path),
    multiple=True,
)
@click.option("--out-md", type=click.Path(path_type=Path), required=True)
@click.option("--out-json", type=click.Path(path_type=Path), required=True)
def render_weather(
    weather_json: Path,
    build_results: tuple[Path, ...],
    out_md: Path,
    out_json: Path,
) -> None:
    weather = WeatherReport.model_validate_json(weather_json.read_text())
    loaded: list[BuildResult] = []
    for path in build_results:
        if path.is_dir():
            for child in sorted(path.rglob("build-results-*.json")):
                loaded.append(BuildResult.model_validate_json(child.read_text()))
        elif path.is_file():
            loaded.append(BuildResult.model_validate_json(path.read_text()))

    merged = merge_weather_and_builds(weather, loaded)
    out_md.parent.mkdir(parents=True, exist_ok=True)
    out_json.parent.mkdir(parents=True, exist_ok=True)
    out_md.write_text(render_weather_md(merged))
    out_json.write_text(merged.model_dump_json(indent=2) + "\n")


@cli.command("self-test")
def self_test() -> None:
    old_lock = {
        "$declared": {"nixpkgs": "github:NixOS/nixpkgs?ref=nixos-unstable-small"},
        "nixpkgs": {
            "type": "github",
            "owner": "NixOS",
            "repo": "nixpkgs",
            "rev": "11111111aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
            "lastModified": 1700000000,
        },
        "unchanged": {
            "type": "github",
            "owner": "example",
            "repo": "same",
            "rev": "22222222bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
            "lastModified": 1700000000,
        },
    }
    new_lock = {
        "$declared": old_lock["$declared"],
        "nixpkgs": {
            "type": "github",
            "owner": "NixOS",
            "repo": "nixpkgs",
            "rev": "33333333cccccccccccccccccccccccccccccccc",
            "lastModified": 1700345600,
        },
        "unchanged": old_lock["unchanged"],
    }
    moved = diff_locks(old_lock, new_lock, fetch_commits=False)
    assert len(moved) == 1
    assert moved[0].name == "nixpkgs"
    assert moved[0].old_date == "2023-11-14"
    assert moved[0].new_date == "2023-11-18"
    table = render_pin_table(moved)
    assert "`11111111` (2023-11-14)" in table
    assert "`33333333` (2023-11-18)" in table

    sample_dix = [
        {
            "name": "openssl",
            "status": "Upgraded",
            "kind": "version",
            "versions": [
                {
                    "kind": "changed",
                    "old": {"name": "3.4.0", "amount": 1},
                    "new": {"name": "3.4.1", "amount": 1},
                }
            ],
        },
        {
            "name": "fix-build.patch",
            "status": "Added",
            "kind": "version",
            "versions": [{"kind": "added", "version": {"name": None, "amount": 1}}],
        },
        {
            "name": "src-archive",
            "status": "Upgraded",
            "kind": "version",
            "versions": [
                {"kind": "added", "version": {"name": "1.0.0.tar.gz", "amount": 1}}
            ],
        },
        {
            "name": "nixos-system-a",
            "status": "Upgraded",
            "kind": "version",
            "versions": [
                {"kind": "added", "version": {"name": "27.05.20270101", "amount": 1}}
            ],
        },
    ]
    shared_entry = normalize_dix_diffs(sample_dix)
    assert shared_entry == [("openssl", "Upgraded", "3.4.0 -> 3.4.1")]
    assert all(name != "nixos-system-a" for name, _, _ in shared_entry)
    shared, shared_subsets, host_only = split_host_diffs(
        {
            "a": shared_entry
            + [
                ("furmark", "Upgraded", "2.11 -> 2.12"),
                ("caddy", "Upgraded", "2.9.0 -> 2.9.1"),
            ],
            "b": shared_entry
            + [
                ("furmark", "Upgraded", "2.11 -> 2.12"),
                ("niri", "Upgraded", "26.11 -> 26.12"),
            ],
            "c": shared_entry + [("tmux", "Downgraded", "3.8 -> 3.8b")],
        }
    )
    assert shared == [("openssl", "Upgraded", "3.4.0 -> 3.4.1")]
    assert shared_subsets == [(("a", "b"), [("furmark", "Upgraded", "2.11 -> 2.12")])]
    assert host_only["a"] == [("caddy", "Upgraded", "2.9.0 -> 2.9.1")]
    assert host_only["b"] == [("niri", "Upgraded", "26.11 -> 26.12")]
    assert host_only["c"] == [("tmux", "Downgraded", "3.8 -> 3.8b")]

    assert is_trivial_derivation({"system": "builtin"})
    assert is_trivial_derivation({"structuredAttrs": {"preferLocalBuild": True}})
    assert is_trivial_derivation({"structuredAttrs": {"allowSubstitutes": False}})
    assert is_trivial_derivation({"env": {"preferLocalBuild": "1"}})
    assert not is_trivial_derivation({"system": "x86_64-linux", "name": "caddy-2.11.9"})
    assert normalize_drv_path("abc.drv") == "/nix/store/abc.drv"

    fetched, drvs = parse_dry_run(
        "these 2 derivations will be built:\n"
        "  /nix/store/aaa-foo.drv\n"
        "  /nix/store/bbb-bar.drv\n"
        "these 5 paths will be fetched (10 MiB download, 20 MiB unpacked):\n"
    )
    assert fetched == "5 (10 MiB)"
    assert drvs == ["/nix/store/aaa-foo.drv", "/nix/store/bbb-bar.drv"]

    merged = merge_weather_and_builds(
        WeatherReport(
            hosts={
                "h1": HostWeather(
                    system="x86_64-linux",
                    fetched_summary="these 5 paths will be fetched (10 MiB)",
                    trivial_local_count=3,
                    uncached=[
                        UncachedDrv(
                            drv="/nix/store/a.drv", name="pkg-a", system="x86_64-linux"
                        )
                    ],
                ),
                "h2": HostWeather(system="x86_64-linux", error="boom"),
                "h3": HostWeather(
                    system="aarch64-linux",
                    fetched_summary="these 2 paths will be fetched (4 MiB)",
                    uncached=[
                        UncachedDrv(
                            drv="/nix/store/b.drv", name="pkg-b", system="aarch64-linux"
                        )
                    ],
                ),
            }
        ),
        [
            BuildResult(
                arch="x86_64-linux",
                passed=[
                    BuildItem(name="pkg-ok", drv="/nix/store/ok.drv", hosts=["h1"])
                ],
                failed=[
                    BuildFailure(
                        name="pkg-a",
                        drv="/nix/store/a.drv",
                        hosts=["h1"],
                        log_tail="compile error",
                    )
                ],
            )
        ],
    )
    md = render_weather_md(merged)
    assert "❌ 1 failure" in md
    assert "❌ eval failed" in md
    assert "⚠️ untested/timed out" in md
    assert "pkg-a" in md and "compile error" in md and "pkg-ok" in md

    timeout_md = render_weather_md(
        merge_weather_and_builds(
            WeatherReport(
                hosts={"h1": HostWeather(system="x86_64-linux")},
            ),
            [
                BuildResult(
                    arch="x86_64-linux",
                    total=2,
                    passed=[
                        BuildItem(name="pkg-ok", drv="/nix/store/ok.drv", hosts=["h1"])
                    ],
                    failed=[
                        BuildFailure(
                            name="build-timeout (1 unfinished)",
                            drv="timeout",
                            hosts=["h1"],
                            log_tail="Build timed out after 8400s; 1/2 targets built.",
                            unfinished=[
                                BuildItem(
                                    name="pkg-b",
                                    drv="/nix/store/b.drv",
                                    hosts=["h1"],
                                    arch="x86_64-linux",
                                )
                            ],
                        )
                    ],
                )
            ],
        )
    )
    assert "Show 1 unfinished targets" in timeout_md
    assert "/nix/store/b.drv" in timeout_md
    assert "Retry command" in timeout_md

    shard_plan, matrix_include = plan_build_shards(
        WeatherReport(
            hosts={"h1": HostWeather(system="x86_64-linux")},
            uncached_by_arch={
                "x86_64-linux": [
                    UncachedDrv(
                        drv="/nix/store/a.drv",
                        name="pkg-a",
                        system="x86_64-linux",
                        hosts=["h1"],
                    ),
                    UncachedDrv(
                        drv="/nix/store/b.drv",
                        name="pkg-b",
                        system="x86_64-linux",
                        hosts=["h1"],
                    ),
                    UncachedDrv(
                        drv="/nix/store/c.drv",
                        name="pkg-c",
                        system="x86_64-linux",
                        hosts=["h1"],
                    ),
                ],
                "aarch64-linux": [],
            },
        ),
        {
            "/nix/store/a.drv": {"inputDrvs": {"/nix/store/t.drv": ["out"]}},
            "/nix/store/t.drv": {"inputDrvs": {"/nix/store/b.drv": ["out"]}},
            "/nix/store/b.drv": {"inputDrvs": {}},
            "/nix/store/c.drv": {"inputDrvs": {"/nix/store/shared-leaf.drv": ["out"]}},
            "/nix/store/shared-leaf.drv": {"inputDrvs": {}},
        },
        max_shards_by_arch={"x86_64-linux": 2, "aarch64-linux": 2},
    )
    shard_by_drv = {
        t.drv: s.id
        for s in shard_plan.shards.values()
        if s.mode == "shard"
        for t in s.targets
    }
    assert shard_by_drv["/nix/store/a.drv"] == shard_by_drv["/nix/store/b.drv"]
    assert shard_by_drv["/nix/store/c.drv"] != shard_by_drv["/nix/store/a.drv"]
    assert all(m["arch"] != "aarch64-linux" for m in matrix_include)
    assert "x86_64-linux-checks" in shard_plan.shards
    assert any(m["id"] == "x86_64-linux-checks" for m in matrix_include)

    weighted_plan, _ = plan_build_shards(
        WeatherReport(
            hosts={"h1": HostWeather(system="x86_64-linux")},
            uncached_by_arch={
                "x86_64-linux": [
                    UncachedDrv(
                        drv="/nix/store/aaa-heavy1.drv",
                        name="heavy1",
                        system="x86_64-linux",
                        hosts=["h1"],
                    ),
                    UncachedDrv(
                        drv="/nix/store/bbb-heavy2.drv",
                        name="heavy2",
                        system="x86_64-linux",
                        hosts=["h1"],
                    ),
                    UncachedDrv(
                        drv="/nix/store/ccc-light1.drv",
                        name="light1",
                        system="x86_64-linux",
                        hosts=["h1"],
                    ),
                    UncachedDrv(
                        drv="/nix/store/ddd-light2.drv",
                        name="light2",
                        system="x86_64-linux",
                        hosts=["h1"],
                    ),
                ],
            },
        ),
        {
            "/nix/store/aaa-heavy1.drv": {
                "inputDrvs": {f"/nix/store/d{i}.drv": ["out"] for i in range(50)}
            },
            "/nix/store/bbb-heavy2.drv": {
                "inputDrvs": {f"/nix/store/e{i}.drv": ["out"] for i in range(45)}
            },
            "/nix/store/ccc-light1.drv": {"inputDrvs": {"/nix/store/f1.drv": ["out"]}},
            "/nix/store/ddd-light2.drv": {"inputDrvs": {"/nix/store/f2.drv": ["out"]}},
        },
        max_shards_by_arch={"x86_64-linux": 2},
    )
    weighted_by_drv = {
        t.drv: s.id
        for s in weighted_plan.shards.values()
        if s.mode == "shard"
        for t in s.targets
    }
    assert (
        weighted_by_drv["/nix/store/aaa-heavy1.drv"]
        != weighted_by_drv["/nix/store/bbb-heavy2.drv"]
    )

    v4_plan, _ = plan_build_shards(
        WeatherReport(
            hosts={"h1": HostWeather(system="x86_64-linux")},
            uncached_by_arch={
                "x86_64-linux": [
                    UncachedDrv(
                        drv="/nix/store/aaa-app.drv",
                        name="app",
                        system="x86_64-linux",
                        hosts=["h1"],
                    ),
                    UncachedDrv(
                        drv="/nix/store/bbb-app-go-modules.drv",
                        name="app-go-modules",
                        system="x86_64-linux",
                        hosts=["h1"],
                    ),
                    UncachedDrv(
                        drv="/nix/store/ccc-other-heavy1.drv",
                        name="other-heavy1",
                        system="x86_64-linux",
                        hosts=["h1"],
                    ),
                    UncachedDrv(
                        drv="/nix/store/ddd-other-heavy2.drv",
                        name="other-heavy2",
                        system="x86_64-linux",
                        hosts=["h1"],
                    ),
                ],
            },
        ),
        {
            "/nix/store/aaa-app.drv": {
                "inputs": {"drvs": {"bbb-app-go-modules.drv": {"outputs": ["out"]}}}
            },
            "/nix/store/bbb-app-go-modules.drv": {"inputs": {"drvs": {}}},
            "/nix/store/ccc-other-heavy1.drv": {
                "inputs": {
                    "drvs": {f"d{i}.drv": {"outputs": ["out"]} for i in range(40)}
                }
            },
            "/nix/store/ddd-other-heavy2.drv": {
                "inputs": {
                    "drvs": {f"e{i}.drv": {"outputs": ["out"]} for i in range(35)}
                }
            },
        },
        max_shards_by_arch={"x86_64-linux": 2},
    )
    v4_by_drv = {
        t.drv: s.id
        for s in v4_plan.shards.values()
        if s.mode == "shard"
        for t in s.targets
    }
    assert (
        v4_by_drv["/nix/store/aaa-app.drv"]
        == v4_by_drv["/nix/store/bbb-app-go-modules.drv"]
    )
    assert (
        v4_by_drv["/nix/store/ccc-other-heavy1.drv"]
        != v4_by_drv["/nix/store/ddd-other-heavy2.drv"]
    )

    multi_fail = merge_weather_and_builds(
        WeatherReport(hosts={"h1": HostWeather(system="x86_64-linux")}),
        [
            BuildResult(
                arch="x86_64-linux",
                failed=[
                    BuildFailure(
                        name="check:a", drv="eval-error", hosts=["checks.x86_64-linux"]
                    ),
                    BuildFailure(
                        name="build-timeout (1 unfinished)",
                        drv="timeout:x86_64-linux-0",
                        hosts=["h1"],
                    ),
                ],
            ),
            BuildResult(
                arch="x86_64-linux",
                failed=[
                    BuildFailure(
                        name="check:b", drv="eval-error", hosts=["checks.x86_64-linux"]
                    ),
                    BuildFailure(
                        name="build-timeout (2 unfinished)",
                        drv="timeout:x86_64-linux-1",
                        hosts=["h1"],
                    ),
                ],
            ),
        ],
    )
    assert len(multi_fail.builds.failed) == 4

    cve_report = diff_nixploit_findings(
        {
            "h1": (
                [
                    {
                        "id": "CVE-2026-0001",
                        "package": "openssl",
                        "version": "3.4.0",
                        "cvss": {"base_score": 8.1},
                    },
                    {
                        "id": "CVE-2026-0002",
                        "package": "curl",
                        "version": "8.10.0",
                        "cvss": {"base_score": 9.8},
                        "known_exploited": True,
                    },
                ],
                [
                    {
                        "id": "CVE-2026-0002",
                        "package": "curl",
                        "version": "8.10.0",
                        "cvss": {"base_score": 9.8},
                        "known_exploited": True,
                    },
                    {
                        "id": "CVE-2026-0003",
                        "package": "foo",
                        "version": "1.2.0",
                        "cvss": {"base_score": 5.0},
                    },
                ],
            )
        }
    )
    assert [x.id for x in cve_report.fixed] == ["CVE-2026-0001"]
    assert [x.id for x in cve_report.introduced] == ["CVE-2026-0003"]
    assert [x.id for x in cve_report.remaining_notable] == ["CVE-2026-0002"]
    cve_md = render_nixploit_md(cve_report)
    assert "### Fixed CVEs" in cve_md
    assert "### New CVEs" in cve_md
    assert "### Remaining KEV / High+ CVEs" in cve_md
    click.echo("self-test passed")


if __name__ == "__main__":
    cli()
