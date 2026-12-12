#!/usr/bin/env python3
"""Real programs, changed a little, give what Elixir gives.

scripts/generate-changed-cases.py takes programs people wrote (tests/fixtures
and examples) and makes one small change that keeps a program's meaning: a
value in parentheses, a call turned into a pipe or a pipe into a call, a
value bound to a name first, a type written or left out, a body begun with
600 bindings. Every refusal the random search found in ordinary code was
such a change around it.

harness/changed-cases.json.xz holds the changed programs and test files
(cases) and, for each, one answer and where it is from
(scripts/record-changed-cases.py records them; Elixir is not run here):

- a program that is an Elixir program, as it is written or once its types
  are taken away (via tells those held by their twins), is held to the
  status Elixir ends with and what it prints (source "elixir");
- a case that is not (a test file, whose runner is alchem's own; a program
  that names a sum type, that Elixir refuses or that calls what Elixir has
  not) is held to what `alchem` gave when it was recorded, or to being
  refused, and why it is no Elixir program is kept with it (only). A test
  file, run with `test --seed 1`, is held to the line that counts its tests
  and failures and to the tests that fail. OWN is the most there may be of
  them.

What a case writes on standard error is alchem's own, and is held to what it
was when recorded (stderr): a refusal's message and place among it.

A program that is Elixir's and that alchem answers otherwise, or refuses, is
listed in harness/changed-differences.tsv with its cause, one of CAUSES. It
is held to what alchem gives now; one that comes to give Elixir's answer is
struck from the list (record-changed-cases.py --probe), and LISTED, the
most that may be listed, comes down with it. The list only gets shorter.

The changes themselves are checked first, on lines written here: what each
makes of a line, and the lines it leaves alone.
"""
from concurrent.futures import ThreadPoolExecutor
from importlib.util import module_from_spec, spec_from_file_location
import json
import lzma
from pathlib import Path
import threads
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
CASES = ROOT / 'harness/changed-cases.json.xz'
DIFFERENCES = ROOT / 'harness/changed-differences.tsv'
# The most cases that may be listed as differing from Elixir, and the most
# that may be held to alchem's own answer. (OWN rose once, by six, as LISTED
# fell by six: a for of IO.puts asked for list[tuple[]] gave [{}, ...] where
# Elixir gives [:ok, ...], and is refused with the type to write; a refused
# case is asked of Elixir as written, which with its types is no Elixir
# program.)
LISTED = 0
OWN = 234
# Why a listed case differs: wrong (a value Elixir does not give, or one
# where Elixir fails: to mend), refused (Elixir gives a value and alchem
# refuses the program: to mend), message (both fail, and alchem says
# something else: to mend) or documented (a spec or docs/elixir-parity.md
# records it).
CAUSES = {
}
# (the change, a line, what it makes of it: every text it may give).
CHANGES = [
    ('parens', '    x = f(1) + 2', ['    x = (f(1) + 2)']),
    ('parens', '    x: integer = f(1)', ['    x: integer = (f(1))']),
    ('parens', '    x = if a do', []),
    ('parens', '    x = "a #{b} c"', ['    x = ("a #{b} c")']),
    ('parens', '    x = fn v -> v end', ['    x = (fn v -> v end)']),
    ('condition', '    if a > 1 do', ['    if (a > 1) do']),
    ('condition', '    case Map.get(m, "k") do', ['    case (Map.get(m, "k")) do']),
    ('condition', '    unless done?(x) do', ['    unless (done?(x)) do']),
    ('condition', '    x = 1', []),
    ('unannotated', '    x: list[integer] = [1, 2]', ['    x = [1, 2]']),
    ('unannotated', '    x = [1, 2]', []),
    ('unannotated', '    %P{x: 1}', []),
    ('annotated', '    x = 12', ['    x: integer = 12']),
    ('annotated', '    x = "a"', ['    x: string = "a"']),
    ('annotated', '    x = 1.5', ['    x: float = 1.5']),
    ('annotated', '    x = true', ['    x: boolean = true']),
    ('annotated', '    x = f(1)', []),
    ('piped', '    x = Enum.map(xs, f)', ['    x = (xs |> Enum.map(f))']),
    ('piped', '    IO.puts(String.upcase(name))', ['    (String.upcase(name) |> IO.puts())', '    IO.puts((name |> String.upcase()))']),
    ('piped', '    x = Enum.map([1, 2], f)', ['    x = ([1, 2] |> Enum.map(f))']),
    ('piped', '    x = Enum.map(a + b, f)', []),
    ('piped', '    x = xs |> Enum.map(f)', []),
    ('piped', '    x = Enum.count()', []),
    ('called', '    x = xs |> Enum.map(f)', ['    x = Enum.map(xs, f)']),
    ('called', '    xs |> Enum.count()', ['    Enum.count(xs)']),
    ('called', '    x = xs |> Enum.map(f) |> Enum.count()', []),
    ('called', '    x = a + b |> Enum.map(f)', []),
    ('bound', '    IO.puts(String.upcase(name))', ['    changed_1 = String.upcase(name)\n    IO.puts(changed_1)']),
    ('bound', '    IO.inspect(a, b)', []),
    ('bound', '    x = IO.inspect(a)', []),
    ('hoisted', '    x = Enum.map(xs, fn(v: integer): integer do v + 1 end)', ['    changed_1 = fn(v: integer): integer do v + 1 end\n    x = Enum.map(xs, changed_1)']),
    ('hoisted', '    x = Enum.map(xs, fn v -> v + 1 end)', []),
    ('hoisted', '    f = fn(v: integer): integer do v + 1 end', []),
    ('padded', '  def f(x: integer): integer do', ['  def f(x: integer): integer do' + ''.join(f'\n    padding_{k} = ' + ('1' if k == 1 else f'padding_{k - 1} + 1') for k in range(1, 601))]),
    ('padded', '  test "adds" do', ['  test "adds" do' + ''.join(f'\n    padding_{k} = ' + ('1' if k == 1 else f'padding_{k - 1} + 1') for k in range(1, 601))]),
    ('padded', '  def f(x), do: x', []),
    ('padded', '  def f(a,', []),
]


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
    """The cases, their answers and the differences, as they must hold
    together: every case one answer with its source, every one that is no
    Elixir program its reason, and every listed difference an Elixir
    program with alchem's own answer, which is not Elixir's."""
    cases = json.loads(lzma.decompress(CASES.read_bytes()))
    differing = listed()
    numbers = {str(n) for n in range(len(cases['cases']))}
    assert numbers == set(cases['answers']) == set(cases['source']), 'a case without one answer and one source'
    assert set(cases['source'].values()) <= {'elixir', 'alchem'}, set(cases['source'].values())
    assert set(cases['only']) == {n for n, source in cases['source'].items() if source == 'alchem'}, 'a case that is no Elixir program without its reason'
    assert len(cases['only']) <= OWN, f"{len(cases['only'])} cases are held to alchem's own answer, and OWN is {OWN}: a case that is Elixir's is held to Elixir"
    assert all(cases['source'][n] == 'elixir' for n in cases['via']) and set(cases['via'].values()) <= {'twin'}
    assert set(differing.values()) <= set(CAUSES), sorted(set(differing.values()) - set(CAUSES))
    assert all(kind in ('wrong', 'refused', 'message', 'documented') for kind, _ in CAUSES.values())
    assert len(differing) <= LISTED, (len(differing), LISTED)
    assert set(differing) == set(cases['differing']), 'the differences listed are not those recorded'
    assert all(cases['source'][n] == 'elixir' and cases['differing'][n] != cases['answers'][n] for n in differing), 'a difference listed that is none'
    assert all(cases['source'][n] == 'elixir' and cases['answers'][n][0] != 0 for n in cases['refused']), 'a program refused where Elixir gives a value, and not listed'
    assert set(cases['stderr']) <= numbers
    return cases, differing


def verify(compiler):
    made = load('changed_cases', ROOT / 'scripts/generate-changed-cases.py')
    for kind, line, wanted in CHANGES:
        assert made.sites(kind, line) == wanted, (kind, line, made.sites(kind, line), wanted)
    # What records the answers is tried here: what a test run is held to.
    recorder = load('record_changed_cases', ROOT / 'scripts/record-changed-cases.py')
    recorder.examples()
    builder = load('build_alchem', ROOT / 'scripts/build-alchem.py')
    cases, differing = held()
    assert sum(recorder.tested(text) for text in cases['cases']) >= 100, 'too few test files'
    assert sum(answer is None or answer[1] is None for answer in cases['answers'].values()) >= 10, 'too few refusals'
    wanted = {**cases['answers'], **cases['differing'], **{n: None for n in cases['refused']}}
    with tempfile.TemporaryDirectory(prefix='alchem-changed-') as top:
        alchem = Path(top) / 'alchem'
        builder.build(compiler, alchem, builder.platform_of(compiler).startswith('darwin/'))
        with ThreadPoolExecutor(threads.count()) as pool:
            gave = list(pool.map(lambda text: recorder.observed(alchem, text), cases['cases']))
    mended = [n for n in differing if gave[int(n)][:2] == cases['answers'][n]]
    assert not mended, f'cases {mended[:8]} are listed as differing from Elixir and give its answers now: scripts/record-changed-cases.py --probe strikes them (and LISTED comes down)'
    def answer(n, got):
        return got[:2] if got[1] is not None or recorder.tested(cases['cases'][int(n)]) else None
    found = [(n, cases['cases'][n][-300:], f"{cases['source'][str(n)]}: {wanted[str(n)]}" + (f' (listed: {differing[str(n)]})' if str(n) in differing else ''), got)
             for n, got in enumerate(gave) if answer(str(n), got) != wanted[str(n)] or got[2] != cases['stderr'].get(str(n), '')]
    assert not found, (len(found), found[:4])
    total = len(cases['cases'])
    elixir = sum(source == 'elixir' for source in cases['source'].values())
    tests = sum(recorder.tested(text) for text in cases['cases'])
    kinds = {kind: sum(CAUSES[cause][0] == kind for cause in differing.values()) for kind in ('wrong', 'refused', 'message', 'documented')}
    print(f"changed: {len(CHANGES)} lines are changed as said; {total} changed cases: {elixir - len(differing)} give what Elixir gives ({sum(n not in differing for n in cases['via'])} of them by their twins, and {len(cases['refused'])} refused, where Elixir fails), "
          f"{tests} test files their counts and the tests that fail, {total - elixir - tests} that are no Elixir programs what alchem gave when recorded, "
          f"and {len(differing)} are listed as differing from Elixir: {kinds['wrong']} wrong values, {kinds['refused']} refused, {kinds['message']} failures of another text, {kinds['documented']} documented")


if __name__ == '__main__':
    verify(Path(sys.argv[1]).resolve())
