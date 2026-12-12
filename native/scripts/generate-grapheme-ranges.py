#!/usr/bin/env python3
"""spec/grapheme-ranges.json from Unicode's own data, for the grapheme
runtime (spec/graphemes-x86_64.s, scripts/generate-grapheme-runtime.py).

    generate-grapheme-ranges.py UCD

UCD is a directory holding GraphemeBreakProperty.txt, emoji-data.txt and
DerivedCoreProperties.txt of the Unicode version the file names (Elixir's,
which harness/graphemes.py checks), as unicode.org publishes them under
Public/VERSION/ucd (auxiliary/, emoji/ and the directory itself). Each code
point's class is its Grapheme_Cluster_Break, else 14 where it is
Extended_Pictographic, else 15 where its Indic_Conjunct_Break is Consonant;
Hangul syllables are classed by the runtime. The digests of the three files
are kept with the ranges.
"""
import hashlib
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
TARGET = ROOT / 'spec/grapheme-ranges.json'
VERSION = '17.0.0'
FILES = ('GraphemeBreakProperty.txt', 'emoji-data.txt', 'DerivedCoreProperties.txt')
CLASSES = {'CR': 1, 'LF': 2, 'Control': 3, 'Extend': 4, 'ZWJ': 5, 'Regional_Indicator': 6, 'Prepend': 7, 'SpacingMark': 8,
           'L': 9, 'V': 10, 'T': 11, 'LV': 12, 'LVT': 13}
PICTOGRAPHIC = 14
CONSONANT = 15


def read(path, field=None):
    """Code point to value of a property file: the second field, or the
    third of the lines whose second is field."""
    found = {}
    for line in path.read_text(encoding='utf-8').splitlines():
        line = line.split('#')[0].strip()
        if not line:
            continue
        parts = [part.strip() for part in line.split(';')]
        if field is not None and parts[1] != field:
            continue
        first, _, last = parts[0].partition('..')
        for point in range(int(first, 16), int(last or first, 16) + 1):
            found[point] = parts[2] if field is not None else parts[1]
    return found


def classes(breaks, emoji, incb):
    """The class of each code point that has one, Hangul syllables left out."""
    found = {}
    for point in range(0x110000):
        if 0xAC00 <= point <= 0xD7A3:
            continue
        kind = CLASSES.get(breaks.get(point), 0)
        if kind == 0 and emoji.get(point) == 'Extended_Pictographic':
            kind = PICTOGRAPHIC
        if kind == 0 and incb.get(point) == 'Consonant':
            kind = CONSONANT
        if kind:
            found[point] = kind
    return found


def ranges(found):
    """Runs of one class, each at most 2048 code points."""
    made = []
    for point, kind in sorted(found.items()):
        if made and made[-1][2] == kind and made[-1][1] == point - 1 and point - made[-1][0] < 2048:
            made[-1][1] = point
        else:
            made.append([point, point, kind])
    return made


def examples():
    assert ranges({1: 4, 2: 4, 3: 5, 5: 5}) == [[1, 2, 4], [3, 3, 5], [5, 5, 5]]
    assert len(ranges({point: 3 for point in range(5000)})) == 3
    found = classes({0x94D: 'Extend', 0x300: 'Extend'}, {0x1F600: 'Extended_Pictographic', 0x300: 'Extended_Pictographic'}, {0x915: 'Consonant', 0x94D: 'Linker'})
    assert found == {0x94D: 4, 0x300: 4, 0x1F600: 14, 0x915: 15}, found


def main():
    if sys.argv[1:] == ['--examples']:
        examples()
        print('generate-grapheme-ranges.py: the examples hold')
        return
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    examples()
    ucd = Path(sys.argv[1])
    for name in FILES:
        head = (ucd / name).read_text(encoding='utf-8').splitlines()[:10]
        assert any(f'-{VERSION}.txt' in line or line == f'# Version: {VERSION[:-2]}' for line in head), (name, 'is not of Unicode', VERSION)
    found = classes(read(ucd / FILES[0]), read(ucd / FILES[1]), read(ucd / FILES[2], 'InCB'))
    made = ranges(found)
    head = json.dumps({
        'unicode': VERSION, 'schema_version': 2,
        'format': 'start21 | class4 | (length-1)11; five little-endian bytes; Hangul LV/LVT classified algorithmically; '
                  'class 14 Extended_Pictographic, 15 Indic_Conjunct_Break=Consonant',
        'sources': {name: hashlib.sha256((ucd / name).read_bytes()).hexdigest() for name in FILES}}, indent=1)
    # A range to a line.
    TARGET.write_text(head[:-2] + ',\n "ranges": [\n' + ',\n'.join('  ' + json.dumps(r) for r in made) + '\n ]\n}\n')
    assert json.loads(TARGET.read_text())['ranges'] == made
    print(f'wrote {TARGET.relative_to(ROOT)}: {len(made)} ranges of Unicode {VERSION}')


if __name__ == '__main__':
    main()
