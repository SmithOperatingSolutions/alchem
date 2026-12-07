#!/usr/bin/env python3
"""Write spec/case-special.json: the characters whose upper, lower or title
case is more than one character (Unicode's SpecialCasing.txt, the
unconditional mappings), as Elixir's String.upcase, downcase and capitalize
make them: ß upper-cased is SS. Python's str.upper, lower and title make
them the same way. Development step only, as the Unicode version is that of
the Python that runs it:

    python3 scripts/generate-case-special.py > spec/case-special.json

Each entry is [character, [characters it becomes]]."""
import json
import unicodedata


def special(made):
    return [[c, [ord(x) for x in made(chr(c))]] for c in range(0x80, 0x110000) if len(made(chr(c))) > 1]


print(json.dumps({'unicode': unicodedata.unidata_version, 'upper': special(str.upper), 'lower': special(str.lower), 'title': special(str.title)}, separators=(',', ':')))
