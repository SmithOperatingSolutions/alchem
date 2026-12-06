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

FLOORS holds each measure as it stands. A measure that is worse than its
floor fails: what is held to Elixir is not let go. One that is better
fails too, until its floor is moved to it, so the floor is always where
the compiler is and the next change is measured from there.
"""
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
PARITY = ROOT.parent / 'docs/elixir-parity.md'

# (the floor, whether more is better).
FLOORS = {
    'programs': (129, True),
    'as_written': (129, True),
    'examples': (687, True),
    'departures': (5, False),
    'done': (69, True),
    'partial': (15, False),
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


def verify(compiler=None):
    found = measured()
    assert set(found) == set(FLOORS), set(found) ^ set(FLOORS)
    wrong = []
    for name, (floor, more) in FLOORS.items():
        now = found[name]
        if now == floor:
            continue
        better = now > floor if more else now < floor
        if better:
            wrong.append(f'{name} is {now}, better than its floor {floor}: move the floor to {now} (FLOORS in harness/elixir_coverage.py)')
        else:
            wrong.append(f'{name} is {now}, worse than its floor {floor}: what was held to Elixir is not let go')
    for line in wrong:
        print('FAIL', line)
    assert not wrong, f'{len(wrong)} of {len(FLOORS)} measures'
    print('PASS elixir_coverage: ' + ', '.join(f'{name} {found[name]}' for name in FLOORS) + '; each at its floor, which may only move toward Elixir')


if __name__ == '__main__':
    verify()
