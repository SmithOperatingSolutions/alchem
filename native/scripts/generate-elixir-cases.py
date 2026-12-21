#!/usr/bin/env python3
"""Record what Elixir prints for each example of docs/library-reference.md,
for harness/elixir_parity.py: harness/elixir-cases.json.xz. Not used by
normal builds; needs Elixir (mise install elixir, or erlef/setup-beam).

    generate-elixir-cases.py [--check] [--all] [ELIXIR]

Each example is a script of its lines, a shown value printed with inspect,
run by elixir in an empty directory of its own. It
is run twice: an example whose answer is not the same both times (a clock,
an order Elixir does not keep) is recorded as one Elixir does not run, so
nothing compared depends on the moment. With --check nothing is written:
it ends 1 when the recording is not what this Elixir prints for the
reference as it stands.

Without --check, an example recorded by the same Elixir is taken from the
recording, since the recording is keyed by the example's text: only new
examples are run. --all runs every example; --check always does.
"""
from concurrent.futures import ThreadPoolExecutor
import json
import lzma
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'harness'))
import elixir_parity  # noqa: E402


def answer(elixir, path, entries):
    with tempfile.TemporaryDirectory(prefix='alchem-elixir-case-') as d:
        (Path(d) / 'case.exs').write_text(elixir_parity.elixir_script(entries))
        work = Path(d) / 'work'
        work.mkdir()
        return elixir_parity.run([elixir, str(Path(d) / 'case.exs')], work, b'', path=path)


def main():
    args = [a for a in sys.argv[1:] if a not in ('--check', '--all')]
    elixir = args[0] if args else shutil.which('elixir')
    assert elixir, 'no elixir: mise install elixir, or pass its path'
    elixir = str(Path(elixir).resolve())
    # elixir is a script that needs erl beside it on the PATH.
    erl = shutil.which('erl') or ''
    path = os.pathsep.join([str(Path(elixir).parent)] + ([str(Path(erl).resolve().parent)] if erl else []) + ['/usr/bin', '/bin'])
    version = subprocess.run([elixir, '--short-version'], capture_output=True, text=True, env=dict(os.environ, PATH=path)).stdout.strip()
    cases = elixir_parity.examples()
    held_before = {}
    if '--check' not in sys.argv and '--all' not in sys.argv:
        try:
            before = elixir_parity.recorded()
            if before.get('elixir') == version:
                held_before = dict(before['cases'])
        except (OSError, ValueError, KeyError, lzma.LZMAError):
            held_before = {}
    todo = [c for c in cases if elixir_parity.key(c[1]) not in held_before]
    with ThreadPoolExecutor(os.cpu_count()) as pool:
        first = list(pool.map(lambda c: answer(elixir, path, c[1]), todo))
        again = list(pool.map(lambda c: answer(elixir, path, c[1]), todo))
    made = {}
    for name, entries in cases:
        if elixir_parity.key(entries) in held_before:
            made[elixir_parity.key(entries)] = held_before[elixir_parity.key(entries)]
    for (name, entries), a, b in zip(todo, first, again):
        made[elixir_parity.key(entries)] = a if a == b else ['unsteady', '']
    held = {'elixir': version, 'cases': dict(sorted(made.items()))}
    data = lzma.compress(json.dumps(held, sort_keys=True, indent=0).encode(), preset=9)
    ran = sum(v[0] == 0 for v in made.values())
    if '--check' in sys.argv:
        now = elixir_parity.recorded()
        if now != held:
            changed = [k for k in set(now['cases']) | set(made) if now['cases'].get(k) != made.get(k)]
            # Which examples, and both answers: one that differs on another
            # machine alone is found by what it printed there.
            names = {elixir_parity.key(entries): name for name, entries in cases}
            for k in sorted(changed, key=lambda k: names.get(k, '')):
                print(f'{names.get(k, "an example the reference no longer has")}: recorded {str(now["cases"].get(k))[:300]}, printed {str(made.get(k))[:300]}')
            sys.exit(f'FAIL {elixir_parity.CASES.relative_to(ROOT)} is not what Elixir {version} prints: {len(changed)} examples differ (run scripts/generate-elixir-cases.py)')
        print(f'PASS {elixir_parity.CASES.relative_to(ROOT)}: what Elixir {version} prints for {len(made)} examples, {ran} of which it runs')
        return
    elixir_parity.CASES.write_bytes(data)
    print(f'wrote {elixir_parity.CASES.relative_to(ROOT)}: {len(made)} examples, {ran} run by Elixir {version}, {sum(v[0] == "unsteady" for v in made.values())} unsteady')


if __name__ == '__main__':
    main()
