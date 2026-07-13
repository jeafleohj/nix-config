#!/usr/bin/env python3
"""Gather repository context for generating a commit message from staged changes."""
from __future__ import annotations

import argparse
import json
import os
import subprocess
from pathlib import Path
from typing import Any


def run_git(repo: Path, args: list[str], max_chars: int | None = None) -> dict[str, Any]:
    try:
        proc = subprocess.run(
            ["git", *args],
            cwd=repo,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            timeout=30,
            check=False,
        )
    except Exception as exc:  # pragma: no cover - defensive CLI behavior
        return {"ok": False, "command": ["git", *args], "error": str(exc), "stdout": "", "stderr": ""}

    stdout = proc.stdout
    truncated = False
    if max_chars is not None and len(stdout) > max_chars:
        stdout = stdout[:max_chars]
        truncated = True

    return {
        "ok": proc.returncode == 0,
        "returncode": proc.returncode,
        "command": ["git", *args],
        "stdout": stdout,
        "stderr": proc.stderr,
        "truncated": truncated,
    }


def find_repo_root(path: Path) -> Path:
    result = run_git(path, ["rev-parse", "--show-toplevel"])
    if result.get("ok") and result.get("stdout", "").strip():
        return Path(result["stdout"].strip())
    raise SystemExit(f"Not a git repository: {path}")


def detect_project_files(repo: Path) -> list[str]:
    candidates = [
        "package.json",
        "pnpm-lock.yaml",
        "yarn.lock",
        "package-lock.json",
        "pyproject.toml",
        "requirements.txt",
        "Cargo.toml",
        "go.mod",
        "pom.xml",
        "build.gradle",
        "Dockerfile",
        "docker-compose.yml",
        ".github/workflows",
    ]
    found: list[str] = []
    for candidate in candidates:
        if (repo / candidate).exists():
            found.append(candidate)
    return found


def main() -> None:
    parser = argparse.ArgumentParser(description="Gather staged git context for commit message generation.")
    parser.add_argument("repo", nargs="?", default=os.getcwd(), help="Repository path. Defaults to cwd.")
    parser.add_argument("--diff-chars", type=int, default=50000, help="Maximum staged diff characters to include.")
    args = parser.parse_args()

    repo = find_repo_root(Path(args.repo).resolve())

    context = {
        "repo_root": str(repo),
        "branch": run_git(repo, ["branch", "--show-current"]),
        "staged_stat": run_git(repo, ["diff", "--cached", "--stat"]),
        "staged_name_status": run_git(repo, ["diff", "--cached", "--name-status"]),
        "staged_diff": run_git(repo, ["diff", "--cached"], max_chars=args.diff_chars),
        "recent_commit_subjects": run_git(repo, ["log", "-10", "--pretty=format:%s"]),
        "project_files": detect_project_files(repo),
    }

    print(json.dumps(context, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    main()
