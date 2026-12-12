#!/usr/bin/env python3
"""Real programs, changed a little, give what the pinned compiler's give.

scripts/generate-changed-cases.py takes programs people wrote (tests/fixtures
and examples) and makes one small change that keeps a program's meaning: a
value in parentheses, a call turned into a pipe or a pipe into a call, a
value bound to a name first, a type written or left out, a body begun with
600 bindings. Every refusal the
random search found in ordinary code was such a change around it.

harness/changed-cases.json.xz holds changed programs and test files with the
status and the output of the pinned compiler's program for each (a test file
run with `test --seed 1`). Every one gives the same here, but those listed as
refused: programs the pinned compiler takes and the native one does not,
yet. The list only gets shorter (REFUSED). A change the pinned compiler
refuses is kept, with its message: the native one must refuse it with the
same message at the same line and column. A program that calls a function
whose result follows Elixir where the pinned compiler's did not
(elixir_forms.started) is left out: what it was written for no longer holds
(native/tests/fixtures has its tests as they are now). So is one that
zips a list written out (Enum.zip([[1, 2], [3, 4]]) gives tuples, as
Elixir's), changes the case of a rune of Unicode's special casing ("ß"
upper-cased is "SS"), or writes a ~s, ~c or ~w whose text has an escape
(~s(a\\db) holds DEL, as Elixir's), a ~c that interpolates or a ~w with
a modifier, or makes, writes or reads a Duration or shifts by one (its
microseconds are {count, digits}, its failures Elixir's): elixir_cased.

The changes themselves are checked first, on lines written here: what each
makes of a line, and the lines it leaves alone.
"""
from concurrent.futures import ThreadPoolExecutor
from importlib.util import module_from_spec, spec_from_file_location
import json
import lzma
from pathlib import Path
from elixir_forms import elixir, ended, started, unlaid, differ, elixir_tested
import re
OPTION = re.compile(r'(?<![\w.])(some|ok|error)\(|(?<![\w.])none(?=[,\]})])|^none$')
REBOUND = re.compile(r'immutable binding "[^"]*" already defined|is reserved for a builtin and cannot name a (binding|parameter)|shadows an existing binding|needs a (return )?type in one clause|returns void, which is not a valid type|empty (list|map) requires an expected (list|map) type')
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
CASES = ROOT / 'harness/changed-cases.json.xz'
# The most cases that may be refused.
REFUSED = 0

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


def writes_options(text):
    """Whether a string a text writes holds an option or a result as the
    reference wrote them, some(1) or none: what inspect gives is compared
    with it."""
    i = 0
    while i < len(text):
        c = text[i]
        if c == '#':
            i = text.find('\n', i)
            if i < 0:
                return False
            continue
        if c == '"':
            j = i + 1
            while j < len(text) and text[j] != '"':
                j += 2 if text[j] == '\\' else 1
            if OPTION.search(text[i + 1:j]):
                return True
            i = j + 1
            continue
        i += 1
    return False


def alike(given, case):
    """Whether a run gives what the pinned compiler's gave, as Elixir writes
    it. A refusal is held as its last 600 characters, which begin elsewhere
    once the text is written otherwise: its whole lines are compared from
    the end. A program that fails ends with status 1, as Elixir's scripts
    do, where the pinned runtime's ended with 2 (elixir_forms.ended)."""
    wanted, status = elixir_tested(case[2]), ended(case[1])
    if list(given) == [status, wanted] or [given[0], unlaid(given[1])] == [status, wanted]:
        return True
    if given[0] != status or status == 0:
        return False
    seen, held = given[1].split('\n')[1:], wanted.split('\n')[1:]
    n = min(len(seen), len(held))
    return n > 0 and seen[-n:] == held[-n:]


ZIPPED = re.compile(r'\b(?:Enum|List|Stream)\.zip\(\s*\[')
SPECIAL = {chr(rune) for kind, entries in json.loads((ROOT / 'spec/case-special.json').read_text()).items() if kind != 'unicode' for rune, _ in entries}


# A ~s, ~c or ~w whose text reads an escape, a ~c that interpolates and a
# ~w with a modifier (AlchemTagged.sigil_edits).
SIGILED = re.compile(r"""~[scw][/|"'(\[{<][^\n]*\\|~c[/|"'(\[{<][^\n]*#\{|~w(?:\([^)\n]*\)|\[[^\]\n]*\]|\{[^}\n]*\}|<[^>\n]*>|/[^/\n]*/|\|[^|\n]*\||"[^"\n]*"|'[^'\n]*')[acs]""")


# A Duration's microseconds, which are Elixir's {count, digits}, its ISO 8601
# text and failures, and a shift's failure, Elixir's message.
DURATIONED = re.compile(r'\bDuration\.(?:new!|microseconds|from_iso8601!?|to_iso8601|to_string)(?!\w)|\.shift\(')


# A float JSON writes (1.0, where the reference wrote 1), Base's ignore:
# :whitespace, which the reference refused, URI.new, which reads RFC 3986
# as Elixir's where the reference read Go's URLs, and String.split's
# options, which are read as Elixir reads them (an earlier text of
# language_gaps_test.alc, which asserts the reference's failures of them;
# the suites run the test as it is now).
ENCODED = re.compile(r'JSON\.encode!?\(JSON\.float\(|\bignore: :whitespace\b|\bURI\.new!?\(|parts: must be at least 1')
# A shift to the left whose result does not fit 64 bits, which the reference
# gave the bits that were left of and which fails with integer overflow, as
# + and * do (an earlier text of bitwise_module_test.alc, which asserts
# the bits that were left; the suites run the test as it is now).
SHIFTED = re.compile(r'bits past the sixty-fourth are lost')


def elixir_cased(text):
    """Whether a text zips a list written out, changes the case of a rune
    of the special casing, writes a sigil that reads escapes, a float as
    JSON, Base's ignore: option or URI.new, or shifts past 64 bits: what
    alchem gives follows Elixir there, or fails where Elixir's integer
    grows."""
    cased = re.search(r'\b(?:upcase|downcase|capitalize)\b', text) and any(c in text for c in SPECIAL)
    return bool(ZIPPED.search(text) or cased or SIGILED.search(text) or DURATIONED.search(text) or ENCODED.search(text) or SHIFTED.search(text))


def verify(compiler):
    made = load('changed_cases', ROOT / 'scripts/generate-changed-cases.py')
    for kind, line, wanted in CHANGES:
        assert made.sites(kind, line) == wanted, (kind, line, made.sites(kind, line), wanted)
    builder = load('build_alchem', ROOT / 'scripts/build-alchem.py')
    held = json.loads(lzma.decompress(CASES.read_bytes()))
    refused = set(held['refused'])
    assert len(refused) <= REFUSED, (len(refused), REFUSED)
    assert len(held['cases']) >= 300, len(held['cases'])
    # Test files, run with `test --seed 1`, and texts the pinned command
    # refuses, which must be refused with its message, are among them.
    assert sum(made.tested(case[0]) for case in held['cases']) >= 100, 'too few test files'
    assert sum(case[1] != 0 for case in held['cases']) >= 30, 'too few refusals'
    with tempfile.TemporaryDirectory(prefix='alchem-changed-') as top:
        alchem = Path(top) / 'alchem'
        builder.build(compiler, alchem, builder.platform_of(compiler).startswith('darwin/'))
        # A program left out by its text (departed below) is not run: nothing
        # is checked of what it gives.
        departed = {number for number, case in enumerate(held['cases']) if started(case[0]) or elixir_cased(case[0])}
        with ThreadPoolExecutor(4) as pool:
            found = list(pool.map(lambda numbered: None if numbered[0] in departed and numbered[0] not in refused else made.ran(alchem, numbered[1][0]), enumerate(held['cases'])))
    # Elixir's rebinding (x = x + 1, a parameter or an arm that names a
    # variable bound outside) and variables named as alchem's builtins: what
    # the pinned compiler refused for them runs, or is refused with a place.
    rebound = {number for number, case in enumerate(held['cases']) if number not in departed and case[1] != 0 and REBOUND.search(case[2]) and (found[number][0] == 0 or re.search(r'\.alc:\d+:\d+: ', found[number][1]))}
    departed |= rebound
    # A text that compares what inspect gives with a string written as the
    # reference wrote an option or a result: Elixir writes it otherwise.
    inspected = {number for number, case in enumerate(held['cases']) if number not in departed and writes_options(case[0]) and not alike(found[number], case)}
    departed |= inspected
    # length of a map or a tuple, which the reference counted and Elixir
    # raises ArgumentError for: refused with its place and the size to write.
    sized = {number for number, case in enumerate(held['cases']) if number not in departed and number not in refused and case[1] == 0 and found[number][0] != 0
             and re.search(r"\.alc:\d+:\d+: length requires a list, found (map|tuple)\[[^\n]*: a (map|tuple)'s size is (map|tuple)_size\((map|tuple)\)", found[number][1])}
    departed |= sized
    wrong = [(number, case[0][-400:], case[1:], given) for number, (case, given) in enumerate(zip(held['cases'], found))
             if number not in refused and number not in departed and not alike(given, case)]
    assert not wrong, (len(wrong), [(w[0], w[1][-200:], differ(w[3], [w[2][0], elixir(w[2][1])]) or (w[3][0], w[2][0], w[3][1][-300:], elixir(w[2][1])[-300:])) for w in wrong[:6]])
    still = [number for number in refused if list(found[number]) != [held['cases'][number][1], elixir(held['cases'][number][2])]]
    assert all('E_COMPILE' in found[number][1] for number in still), still
    print(f'changed: {len(CHANGES)} lines are changed as said; {len(held["cases"]) - len(refused) - len(departed)} changed programs give what the pinned compiler gives ({len(departed) - len(rebound) - len(inspected) - len(sized)} call a function whose result follows Elixir, {len(sized)} take length of a map or a tuple and are refused, {len(rebound)} rebind a name as Elixir does, {len(inspected)} compare inspect with an option written as the reference wrote it); {len(still)} of the {len(refused)} known refusals remain')


if __name__ == '__main__':
    verify(Path(sys.argv[1]).resolve())
