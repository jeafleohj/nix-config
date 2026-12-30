"""Offline integration tests with actual Nix store outputs and two file caches."""
import os
from pathlib import Path
import shutil
import subprocess
import sqlite3
import tempfile
import unittest
from unittest.mock import patch

import publish as cache


class Files:
    def __init__(self, root):
        self.root = root

    def get(self, key):
        path = self.root / key
        return path.read_bytes() if path.exists() else None

    def put(self, key, file):
        path = self.root / key
        path.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(file, path)


class Selective(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        root = Path(temp.name)
        key = root / "key"
        env = patch.dict(os.environ, CACHE_KEY=str(key), XDG_STATE_HOME=str(root))
        env.start()
        self.addCleanup(env.stop)
        key.write_text(cache.run("nix", "key", "generate-secret", "--key-name", "test-1"))
        self.pub = subprocess.check_output(["nix", "key", "convert-secret-to-public"],
                                           input=key.read_text(), text=True).strip()
        self.private = Files(root / "private")
        self.public = Files(root / "public")
        self.path = cache.run("nix", "build", "--no-link", "--print-out-paths",
                              "--offline", "--impure", "--expr", """
          let mk = name: text: derivation {
            inherit name; system = builtins.currentSystem;
            builder = "/bin/sh"; args = ["-c" "echo ${text} > $out"];
          }; in mk "cache-test-root" (mk "cache-test-dep" "hello")
        """)
        self.dep, = cache.info(self.path)[self.path]["references"]
        cache.main("enqueue", self.path)
        cache.main("enqueue", self.path)
        self.db = sqlite3.connect(root / "nix-cache/queue.sqlite")
        self.addCleanup(self.db.close)

    def count(self):
        return self.db.execute("SELECT COUNT(*) FROM queue").fetchone()[0]

    def test_split(self):
        cache.run("nix", "copy", "--to", self.public.root.as_uri(), self.dep)
        cache.publish(self.db, self.private, True, self.public.get)
        self.assertEqual(self.count(), 2)
        self.assertFalse(self.private.root.exists())
        cache.publish(self.db, self.private, False, self.public.get)
        self.assertEqual(self.count(), 0)
        self.assertIsNone(self.private.get(cache.metadata(self.dep)))
        self.assertEqual(len(list((self.private.root / "nar").iterdir())), 1)
        self.assertIn(b"Sig: test-1:", self.private.get(cache.metadata(self.path)))
        cache.run("nix", "store", "verify", "--store", self.private.root.as_uri(),
                  "--trusted-public-keys", self.pub, "--sigs-needed", "1", self.path)
        cache.main("enqueue", self.path)
        with patch.object(self.private, "put", side_effect=AssertionError):
            cache.publish(self.db, self.private, False, self.public.get)
        self.assertEqual(self.count(), 0)

    def test_retry(self):
        with patch.object(self.private, "put", side_effect=OSError):
            with self.assertRaises(OSError):
                cache.publish(self.db, self.private, False, self.public.get)
        self.assertEqual(self.count(), 2)
        cache.publish(self.db, self.private, False, self.public.get)
        self.assertEqual(self.count(), 0)
        self.assertEqual(len(list((self.private.root / "nar").iterdir())), 2)

    def test_filter(self):
        for path, ultimate in [(self.path, False), ("/nix/store/" + "a"*32 + "-hm_.sshconfig", True)]:
            self.assertFalse(cache.eligible(path, dict(ultimate=ultimate, deriver="demo.drv")))
        with patch.dict(os.environ, GITHUB_ACTIONS="true"):
            with self.assertRaises(ValueError):
                cache.main("publish")


if __name__ == "__main__":
    unittest.main()
