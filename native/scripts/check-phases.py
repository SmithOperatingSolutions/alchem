#!/usr/bin/env python3
"""Where `alchem check` spends its time, phase by phase.

    check-phases.py [--reps N] NAME=ALCHEM... -- FILE.alc...

Each alchem named checks each file N times (5), in turn, with ALCHEM_TIMES
set: it then writes a mark to standard error where a phase starts and ends
(AlchemJson.mark: the bundle, the check with each file read and parsed, the
library's tables and each walk, the rewriting, the compiler). For each
phase, the least of a file's runs is summed over the files; the table
gives each alchem's seconds, the last's over the first's, and how many
times the phase ran. `all` is the whole command by the clock.

Two alchems built from two commits (scripts/build-alchem.py) show where a
change put time on or took it off; one alone shows where the time goes.
The least of several runs is what a busy machine moves least.
"""
import argparse
import collections
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time


def phases(text):
    """The seconds of each phase and how many times it ran, from the marks
    `T label< microseconds` and `T label> microseconds` among the lines of
    text. A phase within another counts in both."""
    spent, ran, opened = collections.Counter(), collections.Counter(), {}
    for line in text.splitlines():
        words = line.split()
        if len(words) != 3 or words[0] != 'T' or words[1][-1:] not in '<>':
            continue
        name, at = words[1][:-1], int(words[2])
        if words[1].endswith('<'):
            opened[name] = at
        elif name in opened:
            spent[name] += (at - opened.pop(name)) / 1e6
            ran[name] += 1
    return spent, ran


def examples():
    spent, ran = phases('T check< 100\nT walk< 150\nnoise\nT walk> 400\nT walk< 500\nT walk> 600\nT check> 1100\nT lost> 5\n')
    assert dict(ran) == {'walk': 2, 'check': 1}, ran
    assert abs(spent['walk'] - 0.00035) < 1e-9 and abs(spent['check'] - 0.001) < 1e-9, spent


def main():
    examples()
    given = sys.argv[1:]
    if '--' not in given:
        sys.exit(__doc__)
    parser = argparse.ArgumentParser()
    parser.add_argument('--reps', type=int, default=5)
    parser.add_argument('alchems', nargs='+')
    args = parser.parse_args(given[:given.index('--')])
    alchems = [(a.split('=', 1)[0], str(Path(a.split('=', 1)[1]).resolve())) for a in args.alchems]
    files = [Path(f).resolve() for f in given[given.index('--') + 1:]]
    total = {name: collections.Counter() for name, _ in alchems}
    times = {name: collections.Counter() for name, _ in alchems}
    with tempfile.TemporaryDirectory(prefix='alchem-phases-') as home:
        env = dict(os.environ, HOME=home, ALCHEM_TIMES='1')
        for f in files:
            least = {name: {} for name, _ in alchems}
            for _ in range(args.reps):
                for name, alchem in alchems:
                    started = time.monotonic()
                    done = subprocess.run([alchem, 'check', f.name], cwd=f.parent, capture_output=True, text=True, env=env, stdin=subprocess.DEVNULL)
                    spent, ran = phases(done.stderr)
                    spent['all'] = time.monotonic() - started
                    for phase, seconds in spent.items():
                        least[name][phase] = min(seconds, least[name].get(phase, seconds))
                    least[name][''] = ran
            for name, _ in alchems:
                times[name].update(least[name].pop(''))
                total[name].update(least[name])
    first, last = alchems[0][0], alchems[-1][0]
    print(f'{"":10}' + ''.join(f'{name:>12}' for name, _ in alchems) + '   ratio  times')
    for phase, _ in total[first].most_common():
        row = [total[name][phase] for name, _ in alchems]
        print(f'{phase:10}' + ''.join(f'{seconds:12.3f}' for seconds in row) + f'   {total[last][phase] / max(total[first][phase], 1e-9):5.3f}  ' + ' '.join(str(times[name][phase]) for name, _ in alchems))


if __name__ == '__main__':
    main()
