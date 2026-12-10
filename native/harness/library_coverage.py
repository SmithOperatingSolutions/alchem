#!/usr/bin/env python3
"""How much of the library the native test suites run, which may only grow.

The library's functions (library/*.alc, one per `#:` entry) are measured
one by one: a function counts as run when a program of the suites called it
at least once. A copy of native/ is made in which every function of the
library but Sys's begins by calling Sys._lc with its number; Sys._lc, which
only that copy holds, writes the number once per program to the file
ALCHEM_LIBRARY_COVER names (and does nothing where it names none). alchem
is built from that copy with the compiler given (counting), and the gate
suites (harness/suites.py, the suites of harness/fixtures.py) runs with
it, once, what it checks and what is measured besides:

- the test files of tests/fixtures, the programs of tests/programs and the
  tests of examples/kv, which that gate checks;
- the programs of tests/elixir, as Alchem and as Elixir writes them
  (programs), which the gate elixir_programs compares with Elixir's
  answers, run here for what they call.

The test files ran twice before, once for this number: the counting
alchem runs them as fast as alchem does (32 s for both, the files of
tests/fixtures on eight processors) and to the same results, so the one
run is the counted one. The nightly and requested runs run them with
alchem as it is released too (ALCHEM_EVERY_GATE).

A function the copy calls only while Sys._lc itself writes (what it needs
to read the environment and write) counts only where a program calls it
too.

FLOOR is the share of the library's functions that run, in tenths of a
percent. A run below it fails (share_checked, which examples tries): what
the suites run is not let go. One above
it passes and says so, and the floor is moved up when it suits: it does not
fail above, so that pull requests that each raise it do not each have to
move it and then meet the others' moves. A function is run or not whatever the order the
programs run in; one whose run depends on time (a retry, a timeout) could
move the share by a tenth, which the margin allows.

    library_coverage.py COMPILER          the share, from a run of the suites of its own
    library_coverage.py COMPILER --table  and the share of each module
    library_coverage.py COMPILER --missed and the functions of each that did not run
"""
from concurrent.futures import ThreadPoolExecutor
from importlib.util import module_from_spec, spec_from_file_location
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import threads

ROOT = Path(__file__).resolve().parents[1]
REPOSITORY = ROOT.parent
FLOOR = 814
HEAD = re.compile(r'#: (\S+)/(\d+)(?: form (\d+))?( exact)?(?: needs (.*))?')

# Sys._lc: on its first call, the file is opened for appending and a word
# per function number is mapped; Sys.state() + 152 holds where (-1 where
# ALCHEM_LIBRARY_COVER names no file, -2 while it writes, so that what it
# calls counts nothing).
COUNTER = '''#: _lc/1 needs state/0
  def _lc(i: integer): integer do
    s = Sys.state()
    if Sys.peek(s + 152) == 0 do
      Sys.poke(s + 152, -2)
      p = System.get_env("ALCHEM_LIBRARY_COVER", "")
      if p == "" do Sys.poke(s + 152, -1) else
        m = Sys.call(9, 0, 532480, 3, 34, -1, 0)
        Sys.poke(m, Sys.call(2, Sys.addr(p <> "\\x00"), 1089, 420))
        Sys.poke(s + 152, m)
      end
    end
    m = Sys.peek(s + 152)
    if m > 0 and i < 65536 do
      if Sys.peek(m + 8 + 8 * i) == 0 do
        Sys.poke(m + 8 + 8 * i, 1)
        Sys.poke(s + 152, -2)
        t = "#{i}\\n"
        Sys.call(1, Sys.peek(m), Sys.addr(t), byte_size(t))
        Sys.poke(s + 152, m)
      end
    end
    0
  end
'''


def functions():
    """The library's functions in the order the copy numbers them:
    (module, name/arity and form, file, line of its #: entry)."""
    found = []
    for path in sorted((ROOT / 'library').glob('*.alc')):
        for number, line in enumerate(path.read_text().split('\n'), 1):
            head = HEAD.fullmatch(line)
            if head and path.stem != 'Sys':
                form = f' form {head[3]}' if head[3] else ''
                found.append((path.stem, f'{head[1]}/{head[2]}{form}', path.name, number))
    return found


def counted(line, number):
    """A def line with the call of Sys._lc at the start of its body."""
    if line.endswith(' do'):
        return [line, f'    Sys._lc({number})']
    if line.endswith(' end') and ' do ' in line:
        head, _, body = line.partition(' do ')
        return [head + ' do', f'    Sys._lc({number})', '    ' + body[:-len(' end')], '  end']
    raise ValueError(f'a def the copy cannot count: {line}')


def handle(lines, at):
    """1 when the def at lines[at] only makes a handle (%dynamic_supervisor{at:
    d}): the compiler takes such a body as it stands, with nothing before it."""
    return lines[at].endswith(' do') and at + 2 < len(lines) and re.fullmatch(r'\s*%[a-z_]+\{.*\}', lines[at + 1]) is not None and lines[at + 2].strip() == 'end'


def instrumented(text, first):
    """A library file whose functions call Sys._lc, numbered from first; the
    number after its last; and the numbers of those that call it nowhere,
    which are not counted."""
    out, number, current, lines, calls, uncounted = [], first, None, text.split('\n'), {}, set()
    for at, line in enumerate(lines):
        head = HEAD.fullmatch(line)
        if head:
            current = number
            calls[current] = 0
            number += 1
            out.append(line + (' Sys._lc/1' if head[5] else ' needs Sys._lc/1'))
        elif line.startswith('#: struct'):
            current = None
            out.append(line)
        elif current is not None and re.match(r'\s*defp? ', line) and not handle(lines, at):
            out.extend(counted(line, current))
            calls[current] += 1
        else:
            out.append(line)
    return '\n'.join(out), number, {n for n, c in calls.items() if c == 0}


def copy(base):
    """native/ in base with the counted library, its prelude regenerated."""
    tree = base / 'native'
    shutil.copytree(ROOT, tree, ignore=shutil.ignore_patterns('build', '.cache', 'tests', '__pycache__'))
    number, uncounted = 0, set()
    for path in sorted((tree / 'library').glob('*.alc')):
        if path.stem == 'Sys':
            path.write_text(path.read_text().rstrip('\n') + '\n' + COUNTER)
        else:
            text, number, left = instrumented(path.read_text(), number)
            uncounted |= left
            path.write_text(text)
    assert number == len(functions()), (number, len(functions()))
    made = subprocess.run([sys.executable, str(tree / 'scripts/generate-prelude.py')], capture_output=True, text=True, timeout=600)
    assert made.returncode == 0, made.stdout + made.stderr
    return tree, uncounted


def build(tree, compiler, output):
    spec = spec_from_file_location('counted_build_alchem', tree / 'scripts/build-alchem.py')
    builder = module_from_spec(spec)
    spec.loader.exec_module(builder)
    builder.build(compiler, output, builder.platform_of(compiler).startswith('darwin/'))


def counting(compiler, base):
    """alchem built from a copy of native/ in base whose library counts:
    (the alchem, the numbers of the functions that are not counted)."""
    tree, uncounted = copy(base)
    alchem = base / 'alchem-counting'
    build(tree, Path(compiler).resolve(), alchem)
    return alchem, uncounted


def programs(alchem, base, hits):
    """Every program of tests/elixir, run with the counting alchem: a list
    of (what, status, the end of what it said) for those written as Alchem
    writes them that did not end as recorded."""
    env = {'PATH': '/usr/bin:/bin', 'HOME': str(base), 'ALCHEM_LIBRARY_COVER': str(hits)}
    elixir = ROOT / 'tests/elixir'
    work = base / 'counted-programs'
    work.mkdir()

    def program(path):
        place = work / path.stem
        place.mkdir(exist_ok=True)
        shutil.copy(path, place / path.name)
        if (elixir / path.stem).is_dir() and not (place / path.stem).exists():
            shutil.copytree(elixir / path.stem, place / path.stem)
        given = path.with_suffix('.stdin').read_bytes() if path.with_suffix('.stdin').exists() else b''
        command = [str(alchem), 'run', path.name] if path.suffix == '.alc' else [str(alchem), path.name]
        done = subprocess.run(command, cwd=place, capture_output=True, input=given, env=env, timeout=600)
        status = int(path.with_suffix('.status').read_text()) if path.with_suffix('.status').exists() else 0
        expected = path.with_suffix('.stdout').read_bytes()
        return None if (done.stdout, done.returncode) == (expected, status) or path.suffix == '.exs' else (path.name, done.returncode, done.stderr.decode(errors='replace')[-400:])

    with ThreadPoolExecutor(threads.count()) as pool:
        return [failed for failed in pool.map(program, sorted(elixir.glob('*.alc')) + sorted(elixir.glob('*.exs'))) if failed]


def runs(alchem, base, hits):
    """Every program of the suites, run with the counting alchem: a list of
    (what, status) for those that did not end as their suite says."""
    env = {'PATH': '/usr/bin:/bin', 'HOME': str(base), 'ALCHEM_LIBRARY_COVER': str(hits)}

    def suite(folder, place):
        done = subprocess.run([str(alchem), 'test', '-jobs', str(max(1, threads.count() // 3)), folder], cwd=place, capture_output=True, text=True, env=env, timeout=3600)
        return None if done.returncode == 0 else (folder, done.returncode, done.stdout[-1500:])

    fixtures = base / 'fixtures'
    shutil.copytree(ROOT / 'tests/fixtures', fixtures / 'fixtures')
    shutil.copytree(ROOT / 'tests/programs', fixtures / 'programs')
    shutil.copytree(REPOSITORY / 'examples/kv', base / 'kv')
    with ThreadPoolExecutor(4) as pool:
        jobs = [pool.submit(suite, 'fixtures', fixtures), pool.submit(suite, 'programs', fixtures), pool.submit(suite, 'test', base / 'kv')]
        counted = pool.submit(programs, alchem, base, hits)
        return [failed for failed in (job.result() for job in jobs) if failed] + counted.result()


def measured(hits, uncounted):
    """The functions counted, those of them that ran, and for each module
    (counted, ran, the names of those that did not)."""
    listed = functions()
    ran = {int(word) for word in hits.read_text().split()} if hits.exists() else set()
    modules = {}
    for number, (module, name, _, _) in enumerate(listed):
        if number not in uncounted:
            total, run, missed = modules.get(module, (0, 0, []))
            modules[module] = (total + 1, run + (number in ran), missed + ([] if number in ran else [name]))
    return sum(m[0] for m in modules.values()), sum(m[1] for m in modules.values()), modules


def examples():
    """The floor fails where the suites run less: every function counted
    run passes; one in two, and a tenth of a percent under the floor, fail;
    and a file of hits is read as the functions it names."""
    count = len(functions())
    with tempfile.TemporaryDirectory(prefix='alchem-library-coverage-') as top:
        hits = Path(top) / 'hits'
        hits.write_text(''.join(f'{n}\n' for n in range(count)))
        total, ran, _ = measured(hits, set())
        assert (total, ran) == (count, count) and 'floor' in share_checked(total, ran)
        hits.write_text(''.join(f'{n}\n' for n in range(0, count, 2)))
        total, ran, modules = measured(hits, {1})
        assert (total, ran) == (count - 1, (count + 1) // 2) and sum(m[1] for m in modules.values()) == ran
        for total, ran, passes in ((total, ran, False), (1000, FLOOR, True), (1000, FLOOR - 1, False), (1000, FLOOR + 1, True)):
            try:
                share_checked(total, ran)
                assert passes, (total, ran)
            except AssertionError as error:
                assert not passes and 'below the floor' in str(error), (total, ran, error)


def share_checked(total, ran):
    """The share of the functions counted that ran, against FLOOR: what is
    said of it, or an AssertionError below the floor."""
    share = ran * 1000 // total
    assert share >= FLOOR, f'the suites run {ran} of the library\'s {total} functions, {share / 10}%, below the floor of {FLOOR / 10}%'
    raised = f'; better than the floor, which may be moved up to {share}' if share > FLOOR else ''
    return f'the suites run {ran} of the library\'s {total} functions, {share / 10}% (floor {FLOOR / 10}%){raised}'


def verify(compiler, table=False, missed=False):
    examples()
    with tempfile.TemporaryDirectory(prefix='alchem-library-coverage-') as top:
        base = Path(top).resolve()
        alchem, uncounted = counting(compiler, base)
        hits = base / 'hits'
        failed = runs(alchem, base, hits)
        assert not failed, failed
        total, ran, modules = measured(hits, uncounted)
    if table or missed:
        for module, (count, run, names) in sorted(modules.items()):
            print(f'{100 * run / count:6.1f}%  {run:4}/{count:<4} {module}' + (': ' + ' '.join(names) if missed and names else ''))
    print('library coverage: ' + share_checked(total, ran))


if __name__ == '__main__':
    verify(Path(sys.argv[1]), '--table' in sys.argv[2:], '--missed' in sys.argv[2:])
