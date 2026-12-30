"""Run the actual Just recipes with simulated Nix commands, never activate."""
import os
from pathlib import Path
import pty
import sqlite3
import subprocess
import tempfile
import unittest


class Recipes(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.db = self.root / "nix-cache/queue.sqlite"
        nix = self.root / "nix"
        nix.write_text(r'''#!/bin/bash
set -eu
case "$1" in
  eval) printf 'test\ttest-linux\t%s\n' "$(id -un)" ;;
  config) echo test-linux ;;
  run)
    if [[ " $* " == *" home switch "* ]]; then
      [[ "$NH_REVIEWED_RESULT" == "$XDG_STATE_HOME/output" ]]
      echo "mock activation"
      exit
    fi
    [[ -z "${FAIL_BUILD:-}" ]] || exit 1
    [[ "$*" == *--out-link* ]] || exit 0
    touch "$XDG_STATE_HOME/output"
    ln -s "$XDG_STATE_HOME/output" "${!#}" ;;
  path-info)
    echo "inspected result" >&2
    [[ "${!#}" -ef "$XDG_STATE_HOME/output" && -z "${FAIL_QUEUE:-}" ]] || exit 1
    echo '{"/nix/store/aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa-demo":{"ultimate":true,"deriver":"demo.drv","narHash":"test","narSize":42,"references":[]},
    "/nix/store/bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb-home-manager-path":{"ultimate":true,"references":["/nix/store/aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa-demo"]},
    "/nix/store/cccccccccccccccccccccccccccccccc-nix.conf":{"ultimate":true,"deriver":"config.drv","narHash":"config","narSize":123}}' ;;
  *) exit 1 ;;
esac
''')
        nix.chmod(0o700)

    def recipe(self, action, answer="n", **env):
        master, slave = pty.openpty()
        try:
            os.write(master, (answer + "\n").encode())
            return subprocess.run(
                ["just", "-f", "artefacts/just/justfile", action, "test"],
                stdin=slave, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                text=True, timeout=15, cwd=Path(__file__).resolve().parents[2],
                env={**os.environ, "PATH": f"{self.root}:{os.environ['PATH']}",
                     "GITHUB_ACTIONS": "", "XDG_STATE_HOME": str(self.root), **env})
        finally:
            os.close(master)
            os.close(slave)

    def test_success(self):
        for action in ("switch", "build"):
            result = self.recipe(action)
            self.assertEqual(result.returncode, 0, result.stdout)
            self.assertIn("inspected result", result.stdout)
            self.assertNotIn("mock activation", result.stdout)
            with sqlite3.connect(self.db) as db:
                self.assertEqual(db.execute("SELECT size FROM queue").fetchall(), [(42,)])

    def test_skipped(self):
        for action in ("build", "switch"):
            ci = self.recipe(action, GITHUB_ACTIONS="true")
            self.assertEqual(ci.returncode, 0, ci.stdout)
            self.assertNotIn("inspected result", ci.stdout)
            self.assertNotEqual(self.recipe(action, FAIL_BUILD="1").returncode, 0)
            self.assertFalse(self.db.exists())

    def test_collection_failure(self):
        for action in ("build", "switch"):
            result = self.recipe(action, "y", FAIL_QUEUE="1")
            self.assertEqual(result.returncode, 0, result.stdout)
            self.assertIn("Warning: cache queue", result.stdout)
            if action == "switch":
                self.assertIn("mock activation", result.stdout)


if __name__ == "__main__":
    unittest.main()
