#!/usr/bin/env python3
"""alchem check and alchem fmt take a large file in time and memory that
grow as the file does (spec/source-capacity.md, "The alchem command").

A module of 4,000 functions, each function calling the one before it, a
note above every third and an @doc on every fifth, written as the
formatter writes it:

- `alchem fmt --check` finds nothing to change, so every function, note and
  @doc is where it was written: the parser gathers them last first and
  turns them round;
- `alchem run` takes it and prints its sum (growth, below, times `alchem
  check` of it).

And the checker's own processes are over when it has done with them: a
list written within lists within lists, each tried in turn, is checked in
64 GiB of address space. (Every try starts a process to keep its notes,
whose stack is a gigabyte of address space until the process is over; they
were only asked to stop and never ran, 91,000 of them for the program
below, and one more try of the list was the 131,000 a program's address
space holds: the check ended with status 71 and said nothing.)

A program's build too: 60 functions that each inspect a value with options,
rescue a failure and print, and 240 of them, take time that grows as they do
(untyped). For each such arm, call or parameter the whole program or its
whole text was walked again: 240 took twenty times what 60 did.

Expressions within expressions (terms): sums, products, comparisons, ||,
calls, pipes, max, if and case of 16 functions whose types are inferred, each
the operand of the next, take about what they do of 10. An operator types its
sides quietly to choose its form and then where they stand, and each side
typed its own so: every term took twice the time, 14 of them ten seconds and
17 most of a minute.

A hundred ifs and a thousand (branches), ten in a function, are checked in
steps that grow as they do: every if searched the list of all the file's
expressions for its own, and ten times the ifs took 28 times the steps
(and thirty times as long).

Empty lists and maps nothing types (empties) are settled together: 6 of
them in as many functions are read in the rounds that 2 take. Each was
given its type on a round of its own, the whole program read again: a test
file of 174 lines was read 18 times.

Long texts (long_texts): a string of many lines with escapes and #{...}, and
lists of strings on one line, ASCII and not. The place of each part was
counted from the start of its line or its string: alchem check of 4,000 such
lines took over a minute, and alchem fmt of 4,000 strings in a list 15 s.

Forms within forms (within_forms): a call given a call, a text joined to
what an fn or an if gives, a case in an arm or in its subject, a cond, a
receive, an fn of several lines, options within options and ten more, 12
deep and each too long for its line, are formatted in a few times what 6
take, and what is written is what alchem fmt leaves alone. What a form holds
was written on one line to see whether it fits, and again broken, at every
level it stands within: ten calls within each other were written a million
times, and alchem fmt of thirteen of these eighteen did not end.

growth (the gate check_growth, harness/check_growth.py, which runs where
the front end or the compiler changed and in the nightly and requested
runs) takes the module of 4,000 functions and one of 32,000: eight times
the functions take less than twelve times the processor's time (lists
were searched and copied for every function, in the parser, the checker's
passes and the formatter: twice the functions took four times as long, so
eight times would take sixty-four), and 32,000 take less than 4 GiB (2
now; the arena was used up before).

It also takes DEEP, values within values: a list nested eight deep, two
lists in each; inspect of inspect twelve deep; fourteen comparisons
joined by and. The checker types a value quietly to choose how to type it
where it stands, and each level typed what it holds three or four times
over (a list's values for its numbers, its shapes and its options, each
quietly, then where they stand; inspect's argument three times quietly;
the left side of and twice): the checks took 94 s, more than five
minutes and 43 s of the processor. Each is typed quietly once now: the
three take less than a second, and DEEP_SECONDS at the most.

What verify compares between a small file and a large one is counted, not
timed: the steps alchem takes, the functions it begins (harness/steps.py),
which are as many on every machine and beside whatever else runs. The
processor's seconds of the same two checks are not: ten times the ifs took
15 times as long on one machine and 23 on a busy runner, with one compiler,
and 9.8 times the steps on both. Each comparison has a least as well as a
most, for the count's own sake: one that had stopped counting would find the
larger file no more work than the smaller.

growth's time is what the processor spent on the command, not the clock's:
the gates run side by side, and a clock would measure the others too.
"""
import os
import resource
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
import subprocess
import sys
import tempfile

import steps

ROOT = Path(__file__).resolve().parents[1]


def module(count):
    parts = ['defmodule Many do\n']
    for i in range(count):
        if i:
            parts.append('\n')
        if i % 3 == 0:
            parts.append(f'  # The sum up to {i}.\n')
        if i % 5 == 0:
            parts.append(f'  @doc """\n  Adds {i}.\n  """\n')
        parts.append(f'  def f{i}(n: integer): integer do\n    {f"f{i - 1}(n) + {i}" if i else "n"}\n  end\n')
    parts.append(f'\n  def main() do\n    IO.puts(Integer.to_string(f{count - 1}(1)))\n  end\nend\n')
    return ''.join(parts)


NESTED = (
    'defmodule Nested do\n'
    '  def main() do\n'
    '    IO.puts(inspect(Enum.max(Enum.max([[[5], [100], [255]], [[1], [1, 1], [100, -1, 2]], [[9223372036854775807, 42], [1, 42], [0, 10, 0]]]))))\n'
    '  end\n'
    'end\n')


def deep():
    """DEEP: a list nested eight deep, inspect twelve deep and fourteen
    comparisons joined by and, each in a function of its own."""
    listed = '1'
    for _ in range(8):
        listed = f'[{listed}, {listed}]'
    shown = 'x'
    for _ in range(12):
        shown = f'inspect({shown})'
    joined = ' and '.join(f'(x > {i})' for i in range(14))
    return ('defmodule Deep do\n'
            f'  def listed(): string do\n    inspect({listed})\n  end\n\n'
            f'  def shown(x: integer): string do\n    {shown}\n  end\n\n'
            f'  def joined(x: integer): boolean do\n    {joined}\n  end\n\n'
            '  def main() do\n    IO.puts(listed())\n    IO.puts(shown(1))\n    IO.puts(inspect(joined(3)))\n  end\nend\n')


# The most of the processor's seconds the check of expressions of terms may
# take before it is ended (one, where each term is typed once).
TERMS_SECONDS = 30

# What verify compares, in steps: (the smaller file, the larger, the least
# times the smaller's steps the larger may take and the most, what more
# than the most means). Measured 2026-12-24: 240 functions 4.5 times 60; 16 terms 1.8 times
# 10; 2,000 long lines 4.0 times 500, checked and formatted; forms 12 deep 2.6
# times 6; 1,000 ifs 9.8 times 100, and 28 times where each searched for its
# own expression.
COMPARED = {
    'walked': ('60 functions', '240 functions', 2, 10, 'the whole program is walked again for each'),
    'terms': ('expressions of 10 terms', 'expressions of 16 terms', 1.2, 6, 'each term types those within it more than once'),
    'check of long texts': ('alchem check of 500 long lines and strings', 'alchem check of 2,000', 2, 8, 'the place of each part is counted from the start'),
    'fmt of long texts': ('alchem fmt of 500 long lines and strings', 'alchem fmt of 2,000', 2, 8, 'the place of each part is counted from the start'),
    'fmt of forms within forms': ('alchem fmt of forms 6 within each other', 'alchem fmt of forms 12 within each other', 1.3, 8, 'what a form holds is written more than once'),
    'branches': ('100 ifs', '1,000 ifs', 5, 12, 'each if searches for its own expression'),
}

# The most of the processor's seconds DEEP's check may take (less than a
# second now, more than seven minutes before).
DEEP_SECONDS = 8


def long_texts(count):
    """A module with a heredoc of count lines and two lists of count
    strings, each on one line."""
    lines = ''.join(f'    line {i} of "some" words \\"q\\" #{{x}}\n' for i in range(count))
    plain, accented = (', '.join(f'"{mark}{i} of some words"' for i in range(count)) for mark in ('', 'é'))
    return f'defmodule M do\n  def main() do\n    x = 1\n    IO.puts("""\n{lines}    """)\n    IO.inspect(length([{plain}]))\n    IO.inspect(length([{accented}]))\n  end\nend\n'


def measured(compiler, counts, nested=False, deeply=False, walked=()):
    """alchem built by the compiler, over the module of each count: fmt
    --check finds nothing and check takes it; with nested, the nested lists
    are checked first and the module is run, not checked (run checks it);
    with deeply, DEEP is checked too, its seconds as 'deep'; with walked,
    alchem is the one that counts its steps (harness/steps.py) and the
    module of untyped of each count given is checked, their steps as
    'walked', with those of terms, long_texts, within_forms and branches,
    and the rounds of empties. For each count, (the processor's seconds of
    its check, or its run, the most memory in bytes)."""
    spec = spec_from_file_location('build_alchem', ROOT / 'scripts/build-alchem.py')
    builder = module_from_spec(spec)
    spec.loader.exec_module(builder)
    with tempfile.TemporaryDirectory(prefix='alchem-check-scaling-') as top:
        if walked:
            # What is compared is counted, not timed (harness/steps.py).
            alchem = steps.counting(compiler, Path(top) / 'counting')
        else:
            alchem = Path(top) / 'alchem'
            builder.build(compiler, alchem, builder.platform_of(compiler).startswith('darwin/'))

        def run(*arguments, space=None, spent=None, **more):
            """(status, standard output and error, the processor's seconds, the most memory in bytes),
            in so much address space and ended after so many of the processor's seconds, where given."""
            limits = [(kind, most) for kind, most in ((resource.RLIMIT_AS, space), (resource.RLIMIT_CPU, spent)) if most]
            within = (lambda: [resource.setrlimit(kind, (most, most)) for kind, most in limits]) if limits else None
            child = subprocess.Popen([str(alchem), *arguments], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, cwd=top, env={'PATH': '', 'HOME': top, **more}, preexec_fn=within)
            said = child.stdout.read()
            _, status, usage = os.wait4(child.pid, 0)
            return os.waitstatus_to_exitcode(status), said, usage.ru_utime, usage.ru_maxrss * (1 if sys.platform == 'darwin' else 1024)

        def stepped(*arguments, **more):
            """(status, standard output and error, the steps counted)."""
            file = Path(top) / 'steps'
            file.unlink(missing_ok=True)
            status, said, _, _ = run(*arguments, ALCHEM_STEPS=str(file), **more)
            count = steps.read(file)
            assert status != 0 or count > 0, ('nothing was counted', arguments)
            return status, said, count

        if nested:
            (Path(top) / 'nested.alc').write_text(NESTED)
            status, said, _, _ = run('check', 'nested.alc', space=64 << 30)
            assert (status, said) == (0, b''), ('check of nested lists in 64 GiB of address space', status, said[:200])
        taken = {}
        for count in counts:
            file = Path(top) / f'many{count}.alc'
            file.write_text(module(count))
            status, said, _, _ = run('fmt', '--check', file.name)
            assert (status, said) == (0, b''), (count, 'fmt --check', status, said[:200])
            command, printed = ('run', b'%d\n' % (1 + sum(range(count)))) if nested else ('check', b'')
            status, said, seconds, memory = run(command, file.name)
            assert (status, said) == (0, printed), (count, command, status, said[:200])
            taken[count] = (seconds, memory)
        if deeply:
            (Path(top) / 'deep.alc').write_text(deep())
            status, said, seconds, memory = run('check', 'deep.alc')
            assert (status, said) == (0, b''), ('check of DEEP', status, said[:200])
            taken['deep'] = (seconds, memory)
        if walked:
            taken['walked'] = []
            for count in walked:
                (Path(top) / 'walked.alc').write_text(untyped(count))
                status, said, counted = stepped('check', 'walked.alc')
                assert (status, said) == (0, b''), ('check of untyped', count, status, said[:200])
                taken['walked'].append(counted)
        if walked:
            taken['terms'] = []
            for count in (10, 16):
                (Path(top) / 'terms.alc').write_text(terms(count))
                status, said, counted = stepped('check', 'terms.alc', spent=TERMS_SECONDS)
                assert (status, said) == (0, b''), (f'check of expressions of {count} terms, ended after {TERMS_SECONDS} s of the processor', status, said[:200])
                taken['terms'].append(counted)
            for command in ('check', 'fmt'):
                taken[command + ' of long texts'] = []
                for count in (500, 2000):
                    (Path(top) / 'long.alc').write_text(long_texts(count))
                    status, said, counted = stepped(command, 'long.alc')
                    assert status == 0 and (said == b'' or command == 'fmt'), (command + ' of long texts', count, status, said[:200])
                    taken[command + ' of long texts'].append(counted)
        if walked:
            taken['fmt of forms within forms'] = []
            for count in (6, 12):
                (Path(top) / 'within.alc').write_text(within_forms(count))
                status, said, counted = stepped('fmt', 'within.alc', spent=TERMS_SECONDS)
                assert status == 0, (f'fmt of forms {count} within each other, ended after {TERMS_SECONDS} s of the processor', status, said[:200])
                status, said, _, _ = run('fmt', '--check', 'within.alc', spent=TERMS_SECONDS)
                assert (status, said) == (0, b''), (f'fmt --check of what fmt wrote of forms {count} within each other', status, said[:200])
                taken['fmt of forms within forms'].append(counted)
        if walked:
            taken['branches'] = []
            for count in (100, 1000):
                (Path(top) / 'branches.alc').write_text(branches(count))
                status, said, counted = stepped('check', 'branches.alc')
                assert (status, said) == (0, b''), ('check of branches', count, status, said[:200])
                taken['branches'].append(counted)
            # Each round reads the file once (AlchemJson.mark).
            taken['rounds of empties'] = []
            for count in (2, 6):
                (Path(top) / 'empties.alc').write_text(empties(count))
                status, said, _, _ = run('check', 'empties.alc', ALCHEM_TIMES='1')
                assert status == 0, ('check of empties', count, status, said[-200:])
                taken['rounds of empties'].append(said.count(b' read< '))
    return taken


def untyped(count):
    """A module of count functions with what was looked for in the whole
    program again for each of them."""
    one = '''  def f%d(k) do
    x = [k, %d]
    IO.inspect(x, limit: 5, width: 60)

    try do
      IO.inspect(Integer.parse("#{k}"))
      div(k, %d)
    rescue
      e -> IO.puts(Exception.message(e))
    end
  end

'''
    return 'defmodule M do\n' + ''.join(one % (i, i, i) for i in range(count)) + '  def main() do\n' + ''.join(f'    f{i}({i})\n' for i in range(count)) + '  end\nend\n'


def terms(count):
    """A module with a function for each form of expression that holds one of
    its own kind, count deep, of functions whose types are not written."""
    def within(form, first='f(0)'):
        for i in range(1, count):
            first = form(first, i)
        return first
    calls = [f'f({i})' for i in range(count)]
    held = {
        'plus': ' + '.join(calls), 'minus': ' - '.join(calls), 'times': ' * '.join(calls), 'over': ' / '.join(calls),
        'right': within(lambda x, i: f'f({i}) + ({x})'), 'compared': ' and '.join(f'{c} > f(1)' for c in calls),
        'chosen': ' || '.join(f'p({i})' for i in range(count)), 'also': ' && '.join(f'p({i})' for i in range(count)),
        'most': within(lambda x, i: f'max({x}, f({i}))'), 'least': within(lambda x, i: f'min(f({i}), {x})'),
        'called': within(lambda x, i: f'f({x})'), 'piped': '0' + ' |> f()' * count,
        'branched': within(lambda x, i: f'(if f({i}) > 1, do: {x}, else: 0)'), 'asked': within(lambda x, i: f'(if {x} > 1, do: 1, else: 0)'),
        'cased': within(lambda x, i: f'(case {x} do 0 -> 1; y -> y end)'), 'listed': within(lambda x, i: f'[{x}]'),
        'paired': within(lambda x, i: f'{{{x}, f({i})}}'), 'given': within(lambda x, i: f'then({i}, fn _ -> {x} end)')}
    return ('defmodule M do\n  def f(x), do: x + 1\n  def p(x), do: x > 1\n' + ''.join(f'  def {name}(), do: {held[name]}\n' for name in held)
            + '  def main() do\n' + ''.join(f'    IO.inspect({name}())\n' for name in held) + '  end\nend\n')


def within_forms(count):
    """A module with a function for each form that holds one of its own kind
    count deep, each level too long for a line: thirteen alchem fmt did not end
    on at 12 deep, and five it did."""
    words = lambda i: f'"some words that are long enough to make a line too long for it, {i}"'
    numbers = ', '.join(str(i) for i in range(40))

    def within(form, first):
        for i in range(1, count + 1):
            first = form(first, i)
        return first
    held = {
        'joined': ('x', within(lambda x, i: f'Enum.concat({x}, [{numbers}])', '[x]')),
        'mapped': (f'x{count}', within(lambda x, i: f'"text {i} " <> Enum.join(Enum.map(x{i}, fn x{i - 1} -> "more " <> {x} end), "\\n")', 'x0')),
        'asked': ('x', within(lambda x, i: f'"text {i} " <> (if x == {i} do {x} else "b" end)', '"z"')),
        'cased': ('x', within(lambda x, i: f'case x do\n{i} -> {x}\n_ -> {words(i)}\nend', words(0))),
        'optioned': ('x', within(lambda x, i: f'f({words(i)}, a: {x})', words(0))),
        'bound': ('x', within(lambda x, i: f'(\ny{i} = case x do\n{i} -> {x}\n_ -> {words(i)}\nend\ny{i} <> {words(i)}\n)', words(0))),
        'chosen': ('x', within(lambda x, i: f'cond do\nx == {i} -> {x}\ntrue -> {words(i)}\nend', words(0))),
        'stepped': ('x', within(lambda x, i: f'Enum.map(x, fn a{i} ->\nb{i} = {x}\nc{i} = b{i} <> {words(i)}\nc{i}\nend)', words(0))),
        'reduced': ('x', within(lambda x, i: f'Enum.reduce([{numbers}], {x}, fn a{i}, b{i} -> a{i} <> b{i} <> {words(i)} end)', words(0))),
        'received': ('x', within(lambda x, i: f'receive do\n{{:a, {i}}} -> {x}\nafter\n1000 -> {words(i)}\nend', words(0))),
        'handed': ('x', within(lambda x, i: f'f(x, {words(i)}, then: fn a{i} -> {x} end, other: {words(i)})', words(0))),
        'subject': ('x', within(lambda x, i: f'case {x} do\n{words(i)} -> {words(i + 1)}\nother -> other\nend', words(0))),
        'condition': ('x', within(lambda x, i: f'if ({x}) == {words(i)} do {words(i)} else {words(i + 1)} end', words(0))),
        'paired': ('x', within(lambda x, i: f'f({{:ok, {words(i)}, {x}}}, {words(i)})', words(0))),
        'valued': ('x', within(lambda x, i: f'(\nv{i} = if x == {i} do {x} else {words(i)} end\nv{i}\n)', words(0))),
        'tried': ('x', within(lambda x, i: f'try do\n{x}\nrescue\ne -> g(e, {words(i)})\nend', words(0))),
        'listed': ('x', within(lambda x, i: f'[[{numbers}], {x}, [{numbers}]]', words(0))),
        'keyed': ('x', within(lambda x, i: f'%{{first: {words(i)}, second: {x}, third: [{numbers}]}}', words(0)))}
    return 'defmodule Within do\n' + ''.join(f'  def {name}({given}) do\n    {body}\n  end\n\n' for name, (given, body) in held.items()) + 'end\n'


def branches(count):
    """A module of count ifs, ten in a function."""
    held = ''.join(f'    x{j} = if n == {j} do 1 else n end\n' for j in range(10))
    summed = ' + '.join(f'x{j}' for j in range(10))
    return ('defmodule Branches do\n' + ''.join(f'  def f{i}(n: integer): integer do\n{held}    {summed}\n  end\n\n' for i in range(count // 10))
            + '  def main() do\n    IO.puts(f0(3))\n  end\nend\n')


def empties(count):
    """A module of count functions that each print an empty list and an
    empty map no type is known of."""
    return ('defmodule Empties do\n' + ''.join(f'  def e{i}() do\n    IO.inspect([])\n    IO.inspect(%{{}})\n  end\n\n' for i in range(count))
            + '  def main() do\n' + ''.join(f'    e{i}()\n' for i in range(count)) + '  end\nend\n')


def verify(compiler):
    steps.examples()
    taken = measured(compiler, [4000], nested=True, walked=(60, 240))
    times = []
    for name, (smaller, larger, least, most, means) in COMPARED.items():
        small, large = taken.pop(name)
        assert large < most * small, f'{larger} took {large:,} steps and {smaller} {small:,}: more than {most} times ({means})'
        assert large > least * small, f'{larger} took {large:,} steps and {smaller} {small:,}: less than {least} times, so the steps are not counted (harness/steps.py)'
        times.append(f'{name} {large / small:.1f}')
    small, large = taken.pop('rounds of empties')
    assert 0 < large <= small, f'12 empty values nothing types were read in {large} rounds and 4 in {small}: not together'
    (seconds, memory), = taken.values()
    print(f'PASS check scaling: nested lists checked in 64 GiB of address space; alchem fmt and run of 4,000 functions with notes and @doc; run {seconds:.1f} s of the processor, {memory >> 20} MiB; the steps of the larger over the smaller: ' + ', '.join(times))


def growth(compiler):
    taken = measured(compiler, [4000, 32000], deeply=True)
    (small, _), (large, memory), (deeper, _) = taken[4000], taken[32000], taken['deep']
    # (Eight times the functions take eight to ten times as long. A step that
    # copied what was left to do for every function made it sixteen.)
    assert large < 12 * small + 2, f'32,000 functions took {large:.1f} s of the processor and 4,000 {small:.1f} s: more than twelve times'
    assert memory < 4 << 30, f'32,000 functions took {memory >> 20} MiB'
    assert deeper < DEEP_SECONDS, f'values within values (DEEP) took {deeper:.1f} s of the processor, {DEEP_SECONDS} s at the most: a level types what it holds more than once'
    print(f'PASS check growth: alchem fmt and check of 4,000 and 32,000 functions with notes and @doc; check {small:.1f} s and {large:.1f} s of the processor, {memory >> 20} MiB; values within values {deeper:.1f} s')


if __name__ == '__main__':
    verify(Path(sys.argv[1]).resolve())
