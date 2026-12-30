"""Offline integration tests with actual Nix store outputs and two file caches."""
import os
from contextlib import redirect_stdout
from io import StringIO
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

    def test_estimate_matches_private_cache(self):
        cache.run("nix", "copy", "--to", self.public.root.as_uri(), self.dep)
        original = self.db.execute("SELECT * FROM queue").fetchall()
        log = StringIO()
        with patch.dict(os.environ, CACHE_URI="invalid", CACHE_KEY="/missing"), \
                patch.object(cache, "S3", side_effect=AssertionError), \
                patch.object(cache, "upstream", self.public.get), redirect_stdout(log):
            cache.main("estimate")
        self.assertEqual(self.db.execute("SELECT * FROM queue").fetchall(), original)
        self.assertIn("SKIP upstream " + self.dep, log.getvalue())
        self.assertIn("1 outputs", log.getvalue())
        # Use a key name of the same length as the disposable estimate key.
        key = Path(os.environ["CACHE_KEY"])
        key.write_text(cache.run("nix", "key", "generate-secret", "--key-name", "nix-cache-1"))
        cache.publish(self.db, self.private, False, self.public.get)
        size = sum(f.stat().st_size for f in self.private.root.rglob("*") if f.is_file())
        self.assertIn(f"{size:,} bytes", log.getvalue())
        self.assertIn("3 objects", log.getvalue())

    def test_estimate_target_is_isolated(self):
        log = StringIO()
        with patch.object(cache, "upstream", self.public.get), redirect_stdout(log):
            cache.main("estimate", self.dep)
        self.assertNotIn(self.path, log.getvalue())
        self.assertIn(self.dep, log.getvalue())
        self.assertEqual(self.count(), 2)

    def test_estimate_counts_shared_objects_once(self):
        root = self.private.root
        root.mkdir()
        meter = cache.Estimate()
        with redirect_stdout(StringIO()):
            for path in (self.dep, self.path):
                for name in ("archive", "nix-cache-info", cache.metadata(path)):
                    (root / name).write_bytes(b"x")
                meter.measure(root, path, "archive")
        self.assertEqual(sum(meter.sizes.values()), 4)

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

    def test_blocked_root_does_not_stop_independent_upload(self):
        self.db.execute("DELETE FROM queue WHERE path=?", (self.dep,))
        self.db.commit()
        independent = cache.run("nix", "build", "--offline", "--impure", "--no-link",
                                "--print-out-paths", "--expr", """
          derivation {
            name = "cache-test-independent"; system = builtins.currentSystem;
            builder = "/bin/sh"; args = ["-c" "echo independent > $out"];
          }
        """)
        cache.enqueue(self.db, [independent])
        for dry in (True, False):
            log = StringIO()
            with redirect_stdout(log):
                cache.publish(self.db, self.private, dry, self.public.get)
            self.assertIn("BLOCKED " + self.path, log.getvalue())
            self.assertIn(self.dep, log.getvalue())
            self.assertIn(independent, log.getvalue())
            self.assertEqual(self.count(), 2 if dry else 1)
        self.assertIsNotNone(self.private.get(cache.metadata(independent)))
        self.assertIsNone(self.private.get(cache.metadata(self.path)))
        self.assertEqual(self.db.execute("SELECT path FROM queue").fetchone(), (self.path,))

    def test_generated_entries_in_existing_queue(self):
        path = "/nix/store/" + "a" * 32 + "-darwin-uninstaller"
        item = dict(ultimate=True, deriver="demo.drv")
        self.assertFalse(cache.eligible(path, item))
        self.assertTrue(cache.eligible(path + "-1.0", item))
        self.db.execute("DELETE FROM queue")
        self.db.execute("INSERT INTO queue VALUES (?, 'old', 42)", (path,))
        self.db.commit()
        for dry in (True, False):
            cache.publish(self.db, self.private, dry, self.public.get)
            self.assertEqual(self.count(), int(dry))
        self.assertFalse(self.private.root.exists())

    def test_lookup_errors_still_stop_publishing(self):
        with patch.object(self.private, "get", side_effect=PermissionError):
            with self.assertRaises(PermissionError):
                cache.publish(self.db, self.private, False, self.public.get)
        self.assertEqual(self.count(), 2)

    def test_filter(self):
        for path, ultimate in [(self.path, False), ("/nix/store/" + "a"*32 + "-hm_.sshconfig", True)]:
            self.assertFalse(cache.eligible(path, dict(ultimate=ultimate, deriver="demo.drv")))
        with patch.dict(os.environ, GITHUB_ACTIONS="true"):
            with self.assertRaises(ValueError):
                cache.main("publish")


if __name__ == "__main__":
    unittest.main()
