#!/usr/bin/env python3
"""Random programs give what the pinned compiler's give.

harness/programs.json.xz holds cases made by scripts/generate-program-cases.py
from the signatures of the library and the forms of the language, with what
the pinned compiler's program prints for each. Every case prints the same
here, but those listed as refused: programs the pinned compiler takes and the
native one does not, yet. None of these may print anything else, and a
refusal that is mended is struck from the list (the count below), so the list
only gets shorter.
"""
from concurrent.futures import ThreadPoolExecutor
from importlib.util import module_from_spec, spec_from_file_location
import json
import re
import lzma
from pathlib import Path
from elixir_forms import elixir, options, unoptioned
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
CASES = ROOT / 'harness/programs.json.xz'
# The most cases that may be refused.
REFUSED = 0


def load(name, path):
    spec = spec_from_file_location(name, path)
    module = module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


# Atoms Elixir quotes and the reference wrote bare, with Elixir's answers.
# A fetch's result, Elixir's {:ok, value} or :error where the reference
# wrote the option; and a relative path against a relative one, Elixir's
# ".." where the reference left the path as it was.
FETCHED = {'2129': '"{:error, :invalid_format}"', '2899': '"{:error, :invalid_format}"', '2157': '":error"', '4691': '"[:error, :error, :error, :error]"', '4935': '"{:ok, [1000]}"', '6953': '"{:ok, \\"  pad \\"}"', '7161': '":error"', '7009': '"\\"../x\\\\ty\\\\n\\""'}
QUOTED = {'956': '":\\"  pad \\""', '4957': '":\\"\\\\e[9m\\""', '6984': '":\\"<b>\\""', '7832': '":\\"\\""'}
# A date shifted by a unit of time fails with Elixir's message, where the
# reference wrote its own.
SHIFTED = {'150': '"failed: cannot shift date by time scale unit. Expected :year, :month, :week, :day"', '1276': '"failed: cannot shift date by time scale unit. Expected :year, :month, :week, :day"', '1321': '"failed: cannot shift date by time scale unit. Expected :year, :month, :week, :day"', '6478': '"failed: cannot shift date by time scale unit. Expected :year, :month, :week, :day"'}

# A Base ! form fails with Elixir's ArgumentError message ("incorrect
# padding", "non-alphabet character found: ...", the wrong length of base
# 16), where the reference wrote "the encoded text is not valid"; each
# checked under Elixir 1.20.5.
BASED = {'526': '"failed: incorrect padding"', '814': '"failed: incorrect padding"', '1172': '"failed: incorrect padding"', '1177': '"failed: incorrect padding"', '1307': '"failed: incorrect padding"', '1866': '"failed: incorrect padding"', '3325': '"failed: non-alphabet character found: \\" \\" (byte 32)"', '3326': '"failed: non-alphabet character found: \\" \\" (byte 32)"', '3771': '"failed: incorrect padding"', '5755': '"failed: incorrect padding"', '5938': '"failed: incorrect padding"', '6805': '"failed: string given to decode has wrong length. An even number of bytes was expected, got: 9. Double check your string for unwanted characters or pad it accordingly"', '7090': '"failed: incorrect padding"'}
# JSON.decode! fails with Elixir's JSON.DecodeError message, where the
# reference wrote Go's "invalid JSON: ..."; checked under Elixir 1.20.5.
DECODED = {'6425': '"failed: invalid byte 122 at position (byte offset) 1"'}

def as_elixir(wanted):
    """The answers the reference gave, as Elixir writes their values."""
    return {n: (QUOTED | FETCHED | SHIFTED | BASED | DECODED).get(n, quoted_elixir(answer) if isinstance(answer, str) else answer) for n, answer in wanted.items()}


def quoted_elixir(answer):
    """elixir of an answer, the inspected text of what inspect gave: within
    its quotes, where its value is written."""
    made = unoptioned(answer)
    if len(made) >= 2 and made[0] == '"' and made[-1] == '"':
        return '"' + options(made[1:-1]) + '"'
    return options(made)


def key_error_named(wanted, got):
    """Whether got is Elixir's KeyError message where the reference wrote
    its own shorter one, "key :a not found" (or "map key not found"): the same, followed by " in:"
    and the map or list it was not found in (tests/fixtures/key_error_test.alc
    holds the whole messages)."""
    if not isinstance(wanted, str) or not isinstance(got, str) or ' not found in:' not in got:
        return False
    short = re.sub(r'key (.+?) not found in:\\n\\n.*?\\n(?=")', lambda m: 'key ' + m.group(1) + ' not found', got, flags=re.S)
    # (Its Map.fetch! said "map key not found", naming no key.)
    # (And it wrote an atom's name bare, :a"b, which Elixir quotes.)
    bare = lambda text: re.sub(r'[\\"]', '', text)
    return bare(short) == bare(wanted) or re.sub(r'key .+? not found', 'map key not found', short, count=1, flags=re.S) == wanted


def verify(compiler):
    made = load('program_cases', ROOT / 'scripts/generate-program-cases.py')
    builder = load('build_alchem', ROOT / 'scripts/build-alchem.py')
    held = json.loads(lzma.decompress(CASES.read_bytes()))
    refused = set(held['refused'])
    assert len(refused) <= REFUSED, (len(refused), REFUSED)
    with tempfile.TemporaryDirectory(prefix='alchem-programs-') as top:
        alchem = Path(top) / 'alchem'
        builder.build(compiler, alchem, builder.platform_of(compiler).startswith('darwin/'))

        def program(item):
            cases, wanted = item
            return made.differing(alchem, [c for c in cases if c[0] not in refused], as_elixir(wanted))
        with ThreadPoolExecutor(4) as pool:
            found = [d for part in pool.map(program, held['programs']) for d in part]
        found = [d for d in found if not key_error_named(d[2], d[3])]
        assert not found, (len(found), found[:8])
        known = [(c, wanted) for cases, wanted in held['programs'] for c in cases if c[0] in refused]
        with ThreadPoolExecutor(4) as pool:
            still = [d for part in pool.map(lambda k: made.differing(alchem, [k[0]], as_elixir(k[1])), known) for d in part]
        assert all('E_COMPILE' in (d[3] or '') for d in still), still
    total = sum(len(cases) for cases, _ in held['programs'])
    print(f'programs: {total - len(refused)} random programs give what the pinned compiler gives; {len(still)} of the {len(refused)} known refusals remain')


if __name__ == '__main__':
    verify(Path(sys.argv[1]).resolve())
