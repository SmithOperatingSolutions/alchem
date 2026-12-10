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
may be listed, comes down with it. The list only gets shorter.
"""
from concurrent.futures import ThreadPoolExecutor
from importlib.util import module_from_spec, spec_from_file_location
import json
import lzma
from pathlib import Path
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
CASES = ROOT / 'harness/programs.json.xz'
DIFFERENCES = ROOT / 'harness/programs-differences.tsv'
REFUSED = 'refused: '
# The most cases that may be listed as differing from Elixir.
LISTED = 305
# Why a listed case differs, and what the difference is. Each is wrong (a
# value Elixir does not give, or one where Elixir fails: to mend), message
# (both fail, and alchem's failure says something else: to mend) or
# documented (docs/elixir-parity.md records it).
CAUSES = {
    # Wrong values: alchem gives a value Elixir does not.
    'boolean-keyword': ('wrong', 'inspect writes a list of {true, x} and {false, x} as tuples; Elixir as a keyword list, [true: x]'),
    'charlist-unwritten': ('wrong', 'inspect writes a list of 255 sevens, and a list of integers that may be nil, as a list; Elixir as a charlist'),
    'chunk-while': ('wrong', "Enum.chunk_while's functions give {some(chunk) or none, state} and an option; Elixir's give {:cont, chunk, state}, {:cont, state} or {:halt, state}"),
    'count-empty-pattern': ('wrong', 'String.count(text, "") is 0; Elixir counts the places between graphemes, one more than there are graphemes'),
    'parse-beside-own-result': ('wrong', "Integer.parse and Float.parse give {:error, message} in a function that matches Alchem's own ok(...) or error(...); :error elsewhere, as Elixir's"),
    'slide-out-of-range': ('wrong', 'Enum.slide to an index past the end fails; Elixir gives a list'),
    'sort-order-unasked': ('wrong', 'a sort of fewer than two elements fails on an order that is neither :asc nor :desc; Elixir never asks the order of them'),
    'split-other-option': ('wrong', 'String.split fails on an option of another name; Elixir passes it over'),
    # Wrong values: alchem gives a value where Elixir fails.
    'ansi-number': ('wrong', "IO.ANSI's cursor functions and color_background write a number below zero (or past 255); Elixir raises FunctionClauseError"),
    'json-no-encoder': ('wrong', 'JSON.encode! writes a tuple as an array; Elixir raises Protocol.UndefinedError'),
    'length-of-no-list': ('wrong', 'length of a map or a tuple counts its entries; Elixir raises ArgumentError'),
    'pad-negative': ('wrong', 'String.pad_leading and pad_trailing to a count below zero give the text; Elixir raises FunctionClauseError'),
    'replace-empty-match': ('wrong', 'String.replace_leading and replace_trailing of "" give the text; Elixir raises ArgumentError'),
    'slice-negative-step': ('wrong', 'Enum.slice by a range that steps down gives elements; Elixir raises ArgumentError'),
    # Both fail, and what alchem's failure says is its own.
    'message-arithmetic': ('message', 'a division by zero says "division by zero", and a number past what the system holds "integer overflow" or a panic of the runtime; Elixir "bad argument in arithmetic expression" and "a system limit has been reached"'),
    'message-calendar': ('message', "a date, time or zone that cannot be: Elixir's messages name the reason (cannot build date, reason: :invalid_date; cannot parse ... as date; Calendar.ISO's clause)"),
    'message-erlang-argument': ('message', 'a text that is no number: Elixir\'s ArgumentError says "errors were found at the given arguments" and which'),
    'message-function-clause': ('message', "an argument a function has no clause for: Elixir's FunctionClauseError names the function, alchem says what the argument must be"),
    'message-key-error': ('message', "a key not found: Elixir's KeyError shows the key and the map; alchem says \"map key not found\" for Map.fetch!, and writes a function in the map as #Function<>"),
    'message-other': ('message', "other failures whose text is alchem's own: a digit out of its base, a precision out of 0..15, an empty list's first or last, a limit below one, JSON.encode!'s options"),
    'message-out-of-bounds': ('message', 'an index out of bounds: Elixir says the position and the enumerable, alchem "out of bounds error" alone'),
    'message-time-unit': ('message', "a unit of time that is none: Elixir's message lists its units and ends with the one given"),
    'message-version': ('message', 'a version or requirement that is none: Elixir writes a colon before the text, "invalid version: "'),
    # Recorded in docs/elixir-parity.md.
    'ansi-format-text': ('documented', 'IO.ANSI.format gives a string; Elixir chardata'),
    'integer-64-bit': ('documented', "an integer is 64 bits, and arithmetic past them fails; Elixir's integers grow"),
    'option-beside-fetch': ('documented', "Alchem's own some(x) joined with a fetch's {:ok, x} or :error reads the fetch as an option: :error is nil"),
    'refused-unreached': ('documented', 'a call refused when compiled is refused where the program never reaches it; Elixir fails only when it runs the call'),
    'zip-unwritten': ('documented', "Enum.zip/1 of a list of lists that is not written out gives lists, since a tuple's size is part of its type"),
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
