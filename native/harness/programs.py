#!/usr/bin/env python3
"""Random programs give what Elixir gives.

harness/programs.json.xz holds cases made by scripts/generate-program-cases.py
from the signatures of the library and the forms of the language, each with
one answer and where it is from (scripts/record-program-cases.py records
them; Elixir is not run here):

- a case that is an Elixir program once its types are taken away is held to
  what Elixir prints for it (source "elixir");
- a case that is not (it names a sum type, calls a function Elixir's
  library has not, or is refused by Elixir) is held to what alchem printed
  when it was recorded (source "alchem"), and why it is no Elixir program
  is kept with it (only).

A case alchem refuses when it compiles is kept with what `check` says of
it (refused), and must be refused so. Where Elixir fails when it runs the
case that is no difference: what a typed program is refused for, Elixir
raises for.

A case that is an Elixir program and that alchem answers otherwise is
listed in harness/programs-differences.tsv with its cause, one of CAUSES:
a wrong value still to mend, or a difference docs/elixir-parity.md records.
Such a case is held to what alchem gives now, so a wrong value does not
turn into another unseen; one that comes to give Elixir's answer is struck
from the list (record-program-cases.py --probe), and LISTED, the most that
may be listed, comes down with it. The list only gets shorter. (It grew
once, by two: cases that shift an integer past 64 bits and print nothing
of what the shift gave agreed with Elixir while the bits were lost
unseen; a shift that does not fit fails now, as + and * do, which is the
difference of integer-64-bit.)
"""
from concurrent.futures import ThreadPoolExecutor
from importlib.util import module_from_spec, spec_from_file_location
import json
import lzma
import re
from pathlib import Path
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
CASES = ROOT / 'harness/programs.json.xz'
DIFFERENCES = ROOT / 'harness/programs-differences.tsv'
REFUSED = 'refused: '
# The most cases that may be listed as differing from Elixir.
LISTED = 33
# Why a listed case differs, and what the difference is. Each is wrong (a
# value Elixir does not give, or one where Elixir fails: to mend), message
# (both fail, and alchem's failure says something else: to mend) or
# documented (docs/elixir-parity.md records it).
CAUSES = {
    # Recorded in docs/elixir-parity.md.
    'atom-key-order': ('documented', "the order of two atom keys in a KeyError follows the VM's atom table in Elixir"),
    'function-identity': ('documented', "a function in a KeyError has no BEAM module or function number"),
    'ansi-format-text': ('documented', 'IO.ANSI.format gives a string; Elixir chardata'),
    'integer-64-bit': ('documented', "an integer is 64 bits, and arithmetic past them fails; Elixir's integers grow"),
    'parse-beside-own-result': ('documented', "Integer.parse and Float.parse give {:error, message} in a function that writes Alchem's own ok(...) or error(...); :error elsewhere, as Elixir's"),
    'option-beside-fetch': ('documented', "Alchem's own some(x) joined with a fetch's {:ok, x} or :error in one if's or case's arms is refused where the fetch stands; Elixir gives x, nil or the fetch's value"),
    'refused-unreached': ('documented', 'a call refused when compiled (MapSet.to_list of a list, length of a map) is refused where the program never reaches it; Elixir fails only when it runs the call'),
}


def load(name, path):
    spec = spec_from_file_location(name, path)
    module = module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def listed():
    """{number: cause} of the differences listed."""
    found = {}
    for line in DIFFERENCES.read_text().split('\n'):
        if line and not line.startswith('#'):
            number, cause = line.split('\t')
            assert number not in found, number
            found[number] = cause
    return found


def held():
    """The cases, their answers, and the differences, as they must hold
    together: every case one answer with its source, every case that is no
    Elixir program its reason, and every listed difference an Elixir
    program with alchem's own answer, which is not Elixir's."""
    cases = json.loads(lzma.decompress(CASES.read_bytes()))
    differing = listed()
    numbers = [str(n) for part in cases['programs'] for n, _ in part]
    assert len(numbers) == len(set(numbers)) and set(numbers) == set(cases['answers']) == set(cases['source']), 'a case without one answer and one source'
    assert set(cases['source'].values()) <= {'elixir', 'alchem'}, set(cases['source'].values())
    assert set(cases['only']) == {n for n, source in cases['source'].items() if source == 'alchem'}, 'a case that is no Elixir program without its reason'
    assert set(differing.values()) <= set(CAUSES), sorted(set(differing.values()) - set(CAUSES))
    assert all(kind in ('wrong', 'message', 'documented') for kind, _ in CAUSES.values())
    assert len(differing) <= LISTED, (len(differing), LISTED)
    assert set(differing) == set(cases['differing']), 'the differences listed are not those recorded'
    assert all(cases['source'][n] == 'elixir' and cases['differing'][n] != cases['answers'][n] for n in differing), 'a difference listed that is none'
    for n, cause in differing.items():
        wanted, actual = cases['answers'][n], cases['differing'][n]
        if cause == 'function-identity':
            assert re.sub(r'#Function<\d+\.\d+/\d+ in :erl_eval\.expr/6>', '#Function<>', wanted) == actual, n
        if cause == 'atom-key-order':
            # The three held maps have two entries. Only their order can change.
            start, sep, body = wanted.partition(r'not found in:\n\n    %{')
            assert sep and body.endswith(r'}\n"'), n
            pairs = body[:-4]
            assert any(start + sep + pairs[m.end():] + ', ' + pairs[:m.start()] + body[-4:] == actual
                       for m in re.finditer(r', (?=\w+: )', pairs)), n
    assert set(cases['refused']) <= set(numbers)
    assert all(n in differing or cases['answers'][n].startswith('"failed: ' if cases['source'][n] == 'elixir' else REFUSED) for n in cases['refused']), 'a case refused where Elixir gives a value, and not listed'
    return cases, differing


def verify(compiler):
    made = load('program_cases', ROOT / 'scripts/generate-program-cases.py')
    builder = load('build_alchem', ROOT / 'scripts/build-alchem.py')
    cases, differing = held()
    wanted = {**cases['answers'], **cases['differing']}
    refused = cases['refused']
    alone = [case for part in cases['programs'] for case in part if str(case[0]) in refused]
    with tempfile.TemporaryDirectory(prefix='alchem-programs-') as top:
        alchem = Path(top) / 'alchem'
        builder.build(compiler, alchem, builder.platform_of(compiler).startswith('darwin/'))
        with ThreadPoolExecutor(4) as pool:
            found = [d for part in pool.map(lambda part: made.differing(alchem, [case for case in part if str(case[0]) not in refused], wanted), cases['programs']) for d in part]
            checked = list(pool.map(lambda case: made.command(alchem, 'check', made.program([case])[0]), alone))
    told = [(case[0], refused[str(case[0])], said.strip()) for case, (status, _, said) in zip(alone, checked) if status == 0 or said.strip() != refused[str(case[0])]]
    assert not told, ('refused otherwise than recorded, or not refused', told[:4])
    mended = [d[0] for d in found if str(d[0]) in differing and d[3] == cases['answers'][str(d[0])]]
    assert not mended, f'cases {mended[:8]} are listed as differing from Elixir and give its answers now: scripts/record-program-cases.py --probe strikes them (and LISTED comes down)'
    assert not found, (len(found), [(n, lines, f'{cases["source"][str(n)]}: {answer}' + (f' (listed: {differing[str(n)]})' if str(n) in differing else ''), got) for n, lines, answer, got in found[:8]])
    total = len(cases['answers'])
    elixir = sum(source == 'elixir' for source in cases['source'].values())
    kinds = {kind: sum(CAUSES[cause][0] == kind for cause in differing.values()) for kind in ('wrong', 'message', 'documented')}
    print(f'programs: {total} random programs; {elixir - len(differing)} give what Elixir gives ({sum(cases["source"][n] == "elixir" for n in refused)} of them refused when compiled, where Elixir fails), {total - elixir} that are no Elixir programs what they gave when recorded, and {len(differing)} are listed as differing from Elixir: {kinds["wrong"]} wrong values, {kinds["message"]} failures of another text, {kinds["documented"]} documented')


if __name__ == '__main__':
    verify(Path(sys.argv[1]).resolve())
