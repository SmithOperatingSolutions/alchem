#!/usr/bin/env python3
"""Add programs to harness/written-cases.json.xz, the written gate's.

    generate-written-cases.py FILE...       add the programs of these files
    record-held-cases.py written COMPILER   then record what each gives

What each program is held to (what Elixir gives, or alchem where it is no
Elixir program) is recorded by scripts/record-held-cases.py, which this
leaves to run.
"""
import json
import lzma
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
CASES = ROOT / 'harness/written-cases.json.xz'


def main(added):
    held = json.loads(lzma.decompress(CASES.read_bytes())) if CASES.exists() else {'cases': []}
    cases = held['cases'] + [text for text in dict.fromkeys(Path(path).read_text() for path in added) if text not in held['cases']]
    CASES.write_bytes(lzma.compress(json.dumps({**held, 'cases': cases}, sort_keys=True, ensure_ascii=False).encode(), preset=9))
    print(f'{len(cases)} programs; now scripts/record-held-cases.py written COMPILER records what each gives')


if __name__ == '__main__':
    main(sys.argv[1:])
