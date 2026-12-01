#!/usr/bin/env python3
"""Regenerate harness/grapheme-cases.json.xz: where the pinned runtime ends
each grapheme of every text the gates graphemes and string_graphemes take.
Not used by normal builds.

    generate-grapheme-cases.py

The pinned runtime's grapheme code (compiler/library.go.txt of the pinned
tree, between graphemeClass and strGraphemes) is built as a Go program, as
harness/graphemes.py's reference() builds it, which also holds its table of
property ranges to spec/grapheme-ranges.json. Each text is given to it, and
the ends it gives are written by the hex of the text, with the Unicode
version and the hash of that code, which the gates check against
spec/grapheme-ranges.json. Go and the module cache (mise run fetch) are
needed here, and nowhere in the gates."""
import json
import lzma
from pathlib import Path
import random
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'harness'))
import graphemes  # noqa: E402
import string_graphemes  # noqa: E402


def main():
    snapshot = json.loads((ROOT / 'spec/grapheme-ranges.json').read_text())
    texts = graphemes.texts(snapshot) + [data for _, data, _, _ in string_graphemes.cases(random.Random(5151))]
    unique = sorted(set(texts))
    with tempfile.TemporaryDirectory(prefix='alchem-grapheme-cases-') as d:
        oracle, _ = graphemes.reference(Path(d))
        result = subprocess.run([str(oracle)], input=b'\n'.join(data.hex().encode() for data in unique) + b'\n', capture_output=True, timeout=120)
        assert result.returncode == 0, result.stderr
        ends = [json.loads(line) for line in result.stdout.splitlines()]
    assert len(ends) == len(unique), (len(ends), len(unique))
    held = {'unicode': snapshot['unicode'], 'reference_sha256': snapshot['reference_sha256'],
            'bounds': {data.hex(): bounds for data, bounds in zip(unique, ends)}}
    graphemes.CASES.write_bytes(lzma.compress(json.dumps(held, sort_keys=True).encode(), preset=9))
    print(f'wrote {graphemes.CASES.relative_to(ROOT)}: {len(unique)} texts, {graphemes.CASES.stat().st_size} bytes')


if __name__ == '__main__':
    main()
