"""scripts/build-alchem.py's cache of what the compiler made (build/alchem)
is shared by gates that build side by side, each under a lock of its own
key alone: one gate may remove an entry, keeping the twelve used last,
while another lists or reads it. An entry gone between being listed and
being looked at is passed over, and an image gone between being found and
being read is made again; neither fails the build.

The compiler here is the Python interpreter: the source is a program that
prints what it made.
"""
import importlib.util
from pathlib import Path
import sys
import tempfile
import unittest
from unittest import mock

spec = importlib.util.spec_from_file_location('build_alchem_cache', Path(__file__).resolve().parents[1] / 'scripts/build-alchem.py')
build = importlib.util.module_from_spec(spec)
spec.loader.exec_module(build)

GONE = 'f' * 64


class BuildCacheTests(unittest.TestCase):
    def setUp(self):
        self.root = tempfile.TemporaryDirectory()
        self.addCleanup(self.root.cleanup)
        patch = mock.patch.object(build, 'ROOT', Path(self.root.name))
        patch.start()
        self.addCleanup(patch.stop)
        self.held = Path(self.root.name) / 'build/alchem'
        self.held.mkdir(parents=True)
        # More entries than are kept, so that some are removed.
        for i in range(14):
            (self.held / ('%064x' % i)).write_bytes(b'old')

    def test_an_entry_removed_by_another_build_while_listed(self):
        listed = Path.iterdir

        def with_gone(path):
            found = list(listed(path))
            # Listed, then removed by another build before it is looked at.
            return iter(found + [path / GONE] if path == self.held else found)

        with mock.patch.object(Path, 'iterdir', with_gone):
            made = build.compiled(sys.executable, b'print("made")')
        self.assertEqual(made.returncode, 0)
        self.assertEqual(made.stdout, b'made\n')
        self.assertEqual(len([p for p in self.held.iterdir() if len(p.name) == 64]), 12)

    def test_an_image_removed_by_another_build_once_found(self):
        source = b'print("again")'
        first = build.compiled(sys.executable, source)
        self.assertEqual(first.stdout, b'again\n')
        found = Path.exists

        def removed(path):
            # Found, then removed by another build before it is read.
            there = found(path)
            if there and path.parent == self.held and len(path.name) == 64:
                path.unlink()
            return there

        with mock.patch.object(Path, 'exists', removed):
            made = build.compiled(sys.executable, source)
        self.assertEqual(made.returncode, 0)
        self.assertEqual(made.stdout, b'again\n')


if __name__ == '__main__':
    unittest.main()
