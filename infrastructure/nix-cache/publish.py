"""Queue local Nix outputs and publish signed, sparse binary cache entries."""
import json
import os
from pathlib import Path
import re
import sqlite3
import subprocess
import sys
import tempfile
from urllib.error import HTTPError
from urllib.request import urlopen


def run(*args):
    return subprocess.check_output(args, text=True).strip()


def info(*targets):
    return json.loads(run("nix", "path-info", "--json", "--sigs", "-r",
                          "--no-write-lock-file", *targets))


# Exact names avoid excluding versioned packages such as darwin-tools.
GENERATED = {
    "etc", "launchd", "system-applications", "hm-session-vars.sh",
    "darwin-help", "darwin-manual-html", "darwin-manpages", "darwin-option",
    "darwin-rebuild", "darwin-uninstaller", "darwin-version", "darwin-version.json",
    "home-configuration-reference-manpage", "brew", "fonts", "patches",
}


class BlockedDependency(Exception):
    """A missing reference cannot be supplied by this queue."""


def eligible(path, item):
    name = Path(path).name[33:]
    return (item.get("ultimate") is True and item.get("deriver")
            and name not in GENERATED
            and not name.startswith(("hm_", "home-manager-", "darwin-system-",
                                     "nixos-system-", "user-environment", "activation-script",
                                     "sops-nix-", "manifest.json")))


def profile_packages(items):
    # Follow the package environments in the built generation, avoiding
    # unrelated activation scripts and generated configuration files.
    environments = {p for p in items if Path(p).name[33:] in
                    ("home-manager-path", "system-path")}
    if not environments:
        raise ValueError("No package environment in the built profile")
    seen = set(environments)
    pending = list(environments)
    while pending:
        for ref in items[pending.pop()]["references"]:
            if ref not in seen:
                pending.append(ref)
                seen.add(ref)
    return {p: items[p] for p in seen - environments}


def enqueue(db, targets, profile=False):
    items = info(*targets)
    if not all("ultimate" in i for i in items.values()):
        raise ValueError("Nix must support path-info --json --sigs with ultimate")
    if profile:
        items = profile_packages(items)
    count = 0
    with db:
        for path, item in items.items():
            if eligible(path, item):
                count += db.execute("INSERT OR IGNORE INTO queue VALUES (?, ?, ?)",
                                    (path, item["narHash"], item["narSize"])).rowcount
    return count


def upstream(key):
    try:
        with urlopen("https://cache.nixos.org/" + key, timeout=20) as response:
            return response.read()
    except HTTPError as exc:
        if exc.code != 404:
            raise
        return None


class S3:
    def __init__(self, uri):
        match = re.fullmatch(r"s3://([a-z0-9-]+)\?region=([a-z0-9-]+)", uri)
        if not match:
            raise ValueError("Set CACHE_URI to s3://BUCKET?region=REGION")
        self.bucket, self.region = match.groups()

    def call(self, action, key, *args):
        return subprocess.run(["aws", "--profile", "nix-cache-publisher", "--region",
                               self.region, "s3api", action, "--bucket", self.bucket,
                               "--key", key, *args], capture_output=True, text=True)

    def get(self, key):
        with tempfile.TemporaryDirectory() as tmp:
            file = Path(tmp) / "metadata"
            result = self.call("get-object", key, str(file))
            if result.returncode and "(NoSuchKey)" in result.stderr:
                return None
            if result.returncode:
                raise RuntimeError(result.stderr)
            return file.read_bytes()

    def put(self, key, file):
        if key.startswith("nar/"):
            subprocess.run(["aws", "--profile", "nix-cache-publisher", "--region",
                            self.region, "s3", "cp", str(file), f"s3://{self.bucket}/{key}",
                            "--only-show-errors"], check=True)
        else:
            result = self.call("put-object", key, "--body", str(file), "--if-none-match", "*")
            if result.returncode:
                raise RuntimeError(result.stderr)


def metadata(path):
    return Path(path).name[:32] + ".narinfo"


def stage(directory, path, key):
    # Real reference metadata lets Nix validate dependencies without copying
    # their archives. Only upload the new archive and its signed metadata.
    dest = directory.as_uri()
    run("nix", "copy", "--no-recursive", "--to", dest + "?secret-key=" + key, path)
    record = (directory / metadata(path)).read_text()
    archive = re.search(r"^URL: (nar/[a-z0-9.\-]+)$", record, re.M)
    if not archive or "\nSig: " not in record:
        raise ValueError(f"Invalid or unsigned cache entry for {path}")
    return archive[1]


class Estimate:
    """Account for distinct object keys in an initially empty cache."""

    def __init__(self):
        self.sizes = {}

    def measure(self, directory, path, archive):
        added = 0
        for name in (archive, metadata(path), "nix-cache-info"):
            if name not in self.sizes:
                self.sizes[name] = (directory / name).stat().st_size
                added += self.sizes[name]
        print(f"ESTIMATE {added:,} bytes ({added / 2**20:.2f} MiB) {path}", flush=True)

    def report(self):
        total = sum(self.sizes.values())
        print(f"Estimated storage for an empty cache: {total:,} bytes "
              f"({total / 2**20:.2f} MiB), {len(self.sizes)} objects")


def publish(db, remote, dry, public=upstream, *, estimate=False):
    if estimate and (not dry or remote is not None):
        raise ValueError("Estimates require a local dry run")
    meter = Estimate() if estimate else None
    rows = dict(db.execute("SELECT path, hash FROM queue"))
    if not rows:
        print("Queue empty")
        if meter:
            meter.report()
        return
    key = "" if dry else os.environ.get("CACHE_KEY", "")
    if not dry and (not re.fullmatch(r"/[a-zA-Z0-9_./-]+", key) or not Path(key).is_file()):
        raise ValueError("Set CACHE_KEY to an absolute signing key path")
    done = set()
    initialized = False
    planned = []
    blocked = excluded = 0

    def dequeue(path):
        if not dry:
            with db:
                db.execute("DELETE FROM queue WHERE path=? AND hash=?", (path, rows[path]))

    with tempfile.TemporaryDirectory() as tmp:
        directory = Path(tmp)
        if meter:
            disposable = directory / "signing-key"
            disposable.write_text(run("nix", "key", "generate-secret", "--key-name", "nix-cache-1"))
            key = str(disposable)

        def visit(path, items):
            nonlocal initialized
            if path in done:
                return
            item = items[path]
            name = metadata(path)
            record = public(name)
            reason = "upstream"
            if record is None and remote:
                record = remote.get(name)
                reason = "private"
            if record is not None:
                if f"StorePath: {path}".encode() not in record.splitlines():
                    raise ValueError(f"Invalid metadata for {path}")
                (directory / name).write_bytes(record)
                if path in rows:
                    print("SKIP", reason, path)
            else:
                if rows.get(path) != item["narHash"] or not eligible(path, item):
                    raise BlockedDependency(path)
                for ref in item["references"]:
                    if ref != path:
                        visit(ref, items)
                planned.append(item["narSize"])
                if meter:
                    archive = stage(directory, path, key)
                    meter.measure(directory, path, archive)
                    (directory / archive).unlink()
                elif dry:
                    print("WOULD UPLOAD", item["narSize"], path, flush=True)
                else:
                    print("UPLOAD", item["narSize"], path, flush=True)
                    archive = stage(directory, path, key)
                    if not initialized:
                        if remote.get("nix-cache-info") is None:
                            remote.put("nix-cache-info", directory / "nix-cache-info")
                        initialized = True
                    remote.put(archive, directory / archive)
                    remote.put(name, directory / name)
                    (directory / archive).unlink()
            done.add(path)
            if path in rows:
                dequeue(path)

        for path in rows:
            if path in done:
                continue
            if Path(path).name[33:] in GENERATED:
                print("SKIP generated", path)
                excluded += 1
                dequeue(path)
                continue
            if not os.path.lexists(path):
                print("MISSING locally, rebuild or drop:", path)
                blocked += 1
                continue
            try:
                visit(path, info(path))
            except BlockedDependency as exc:
                print("BLOCKED", path, "requires missing or unapproved output", exc)
                blocked += 1
    print(f"{len(planned)} outputs, {sum(planned)} uncompressed NAR bytes, "
          f"{excluded} generated excluded, {blocked} blocked")
    if meter:
        meter.report()


def main(action, *args):
    scoped = action == "estimate" and bool(args and args[0])
    if scoped:
        db = sqlite3.connect(":memory:")
    else:
        state = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state") / "nix-cache"
        state.mkdir(mode=0o700, parents=True, exist_ok=True)
        db = sqlite3.connect(state / "queue.sqlite")
    db.execute("CREATE TABLE IF NOT EXISTS queue(path TEXT PRIMARY KEY, hash TEXT, size INTEGER)")
    if action in ("enqueue", "enqueue-profile") and args:
        count = enqueue(db, args, profile=action == "enqueue-profile")
        print(f"Queued {count} new local outputs")
    elif action == "estimate" and len(args) <= 1:
        if scoped:
            enqueue(db, args)
        print("Checking cache.nixos.org and compressing eligible outputs locally.", flush=True)
        publish(db, None, True, public=upstream, estimate=True)
    elif action == "pending":
        for row in db.execute("SELECT size, path FROM queue ORDER BY path"):
            print(*row)
    elif action == "drop" and len(args) == 1:
        with db:
            print("Removed", db.execute("DELETE FROM queue WHERE path=?", args).rowcount)
    elif action == "publish":
        if args not in ((), ("",), ("--dry-run",)):
            raise ValueError("Expected publish [--dry-run]")
        if os.getenv("GITHUB_ACTIONS"):
            raise ValueError("Publishing is local only")
        dry = args == ("--dry-run",)
        uri = os.getenv("CACHE_URI", "")
        if dry and not uri:
            print("Upstream-only estimate. Private cache not configured.")
        publish(db, S3(uri) if uri or not dry else None, dry)
    else:
        raise ValueError("Unknown queue operation")


if __name__ == "__main__":
    try:
        main(*sys.argv[1:])
    except (OSError, ValueError, RuntimeError, subprocess.CalledProcessError, sqlite3.Error) as exc:
        sys.exit(str(exc))
