#!/usr/bin/env python3
"""How much of Elixir the native compiler is held to, which may only grow.

Each measure counts what another gate checks, from the files it reads: no
program is built here.

- programs: the programs of tests/elixir, each printing what Elixir prints
  (elixir_programs).
- as_written: those of them that run as Elixir writes them, NAME.exs given
  to alchem unchanged.
- examples: the examples of the library reference that print what Elixir
  prints (elixir_parity).
- departures: the examples that differ from Elixir by design. Fewer is
  better.
- done: the rows of docs/elixir-parity.md marked done.
- partial: the rows marked partial. Fewer is better.

FLOORS holds a bound for each measure. A measure worse than its floor
fails: what is held to Elixir is not let go. One better than its floor
passes, and says so: the floor is moved up when it suits, by any change, so
that pull requests that each add a program do not each have to move it
and then meet the others' moves (two pull requests that both set 299 for
what together makes 300 would merge to a floor one short, silently).

What a floor cannot see, the program sets can: against the main branch
(origin/main, fetched where a CI checkout has only the change), every
program of tests/elixir there is still here, and every one held as Elixir
writes it there (not in WRITTEN) still is. So a program let go fails even
while the counts stay above their floors. Where no main branch can be
read (no git, no network), that comparison is skipped, and says so.
"""
from importlib.util import module_from_spec, spec_from_file_location
import os
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
PARITY = ROOT.parent / 'docs/elixir-parity.md'

# (the floor, whether more is better).
FLOORS = {
    'programs': (305, True),
    'as_written': (296, True),
    'examples': (689, True),
    'departures': (5, False),
    'done': (71, True),
    'partial': (16, False),
}


def gate(name):
    spec = spec_from_file_location(name, ROOT / 'harness' / f'{name}.py')
    module = module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def measured():
    programs = gate('elixir_programs')
    parity = gate('elixir_parity')
    scripts = sorted(p.stem for p in (ROOT / 'tests/elixir').glob('*.exs'))
    answers = parity.recorded()['cases']
    compared = [name for name, entries in parity.examples() if answers[parity.key(entries)][0] == 0]
    departures = sum(name in parity.DEPARTURES for name in compared)
    rows = [re.split(r'(?<!\\)\|', line) for line in PARITY.read_text().split('\n') if line.startswith('|')]
    status = [row[2].strip() for row in rows if len(row) > 4]
    return {
        'programs': len(scripts),
        'as_written': len(scripts) - len(set(programs.WRITTEN) & set(scripts)),
        'examples': len(compared) - departures,
        'departures': departures,
        'done': status.count('done'),
        'partial': status.count('partial'),
    }


def base_ref():
    """The main branch to compare with: the merge base with origin/main,
    or origin/main itself where the history is too shallow for one (a CI
    checkout of a pull request's merge, whose main is its first parent),
    fetched first on CI. None where there is none."""
    import subprocess
    def git(*args):
        try:
            return subprocess.run(['git', *args], cwd=ROOT, capture_output=True, text=True, timeout=120)
        except (OSError, subprocess.TimeoutExpired):
            return None
    have = git('rev-parse', '--verify', '--quiet', 'origin/main^{commit}')
    if have is None:
        return None
    if have.returncode != 0 and os.environ.get('GITHUB_ACTIONS') == 'true':
        git('fetch', '--quiet', '--depth=1', 'origin', '+refs/heads/main:refs/remotes/origin/main')
        have = git('rev-parse', '--verify', '--quiet', 'origin/main^{commit}')
    if have is None or have.returncode != 0:
        return None
    base = git('merge-base', 'HEAD', 'origin/main')
    return base.stdout.strip() if base is not None and base.returncode == 0 and base.stdout.strip() else have.stdout.strip()


def held_at(ref):
    """The programs of tests/elixir at ref, and those held as Elixir writes
    them there; None where ref's files cannot be read."""
    import ast
    import subprocess
    try:
        # (From the top of the repository: ls-tree lists only what is
        # under the directory it runs in.)
        listed = subprocess.run(['git', 'ls-tree', '--name-only', f'{ref}:native/tests/elixir'], cwd=ROOT.parent, capture_output=True, text=True, timeout=120)
        source = subprocess.run(['git', 'show', f'{ref}:native/harness/elixir_programs.py'], cwd=ROOT, capture_output=True, text=True, timeout=120)
    except (OSError, subprocess.TimeoutExpired):
        return None
    programs = {name[:-4] for name in listed.stdout.split() if name.endswith('.exs')}
    if listed.returncode != 0 or source.returncode != 0 or not programs:
        return None
    text = source.stdout
    start = text.index('WRITTEN = {')
    written = set(ast.literal_eval(text[start + len('WRITTEN = '):text.index('\n}', start) + 2]))
    return programs, programs - written


def verify(compiler=None):
    found = measured()
    assert set(found) == set(FLOORS), set(found) ^ set(FLOORS)
    wrong = []
    better = []
    for name, (floor, more) in FLOORS.items():
        now = found[name]
        if now == floor:
            continue
        if (now > floor) == more:
            better.append(f'{name} {now} (floor {floor})')
        else:
            wrong.append(f'{name} is {now}, worse than its floor {floor}: what was held to Elixir is not let go')
    ref = base_ref()
    there = held_at(ref) if ref else None
    if there is not None:
        programs = gate('elixir_programs')
        scripts = {p.stem for p in (ROOT / 'tests/elixir').glob('*.exs')}
        held = scripts - set(programs.WRITTEN)
        gone = sorted(there[0] - scripts)
        unheld = sorted((there[1] - held) & scripts)
        if gone:
            wrong.append(f'programs of tests/elixir on main are gone: {", ".join(gone)}')
        if unheld:
            wrong.append(f'programs held as Elixir writes them on main are not here (now in WRITTEN): {", ".join(unheld)}')
    for line in wrong:
        print('FAIL', line)
    assert not wrong, f'{len(wrong)} of {len(FLOORS)} measures'
    against = f'; every program of main ({ref[:9]}) kept and held as there' if there is not None else '; main not read, so its programs not compared'
    raised = f'; better than its floor, which may be moved up: {", ".join(better)}' if better else ''
    print('PASS elixir_coverage: ' + ', '.join(f'{name} {found[name]}' for name in FLOORS) + '; none worse than its floor' + against + raised)


if __name__ == '__main__':
    verify()
