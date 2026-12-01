#!/usr/bin/env python3
"""Record what Elixir prints for each example of docs/library-reference.md,
for harness/elixir_parity.py: harness/elixir-cases.json.xz. Not used by
normal builds; needs Elixir (mise install elixir, or erlef/setup-beam).

    generate-elixir-cases.py [--check] [ELIXIR]

Each example is a script of its lines, a shown value printed with inspect
(charlists: :as_lists), run by elixir in an empty directory of its own. It
is run twice: an example whose answer is not the same both times (a clock,
an order Elixir does not keep) is recorded as one Elixir does not run, so
nothing compared depends on the moment. With --check nothing is written:
it ends 1 when the recording is not what this Elixir prints for the
reference as it stands.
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
    args = [a for a in sys.argv[1:] if a != '--check']
    elixir = args[0] if args else shutil.which('elixir')
    assert elixir, 'no elixir: mise install elixir, or pass its path'
    elixir = str(Path(elixir).resolve())
    # elixir is a script that needs erl beside it on the PATH.
    erl = shutil.which('erl') or ''
    path = os.pathsep.join([str(Path(elixir).parent)] + ([str(Path(erl).resolve().parent)] if erl else []) + ['/usr/bin', '/bin'])
    version = subprocess.run([elixir, '--short-version'], capture_output=True, text=True, env=dict(os.environ, PATH=path)).stdout.strip()
    cases = elixir_parity.examples()
    with ThreadPoolExecutor(os.cpu_count()) as pool:
        first = list(pool.map(lambda c: answer(elixir, path, c[1]), cases))
        again = list(pool.map(lambda c: answer(elixir, path, c[1]), cases))
    made = {}
    for (name, entries), a, b in zip(cases, first, again):
        made[elixir_parity.key(entries)] = a if a == b else ['unsteady', '']
    held = {'elixir': version, 'cases': dict(sorted(made.items()))}
    data = lzma.compress(json.dumps(held, sort_keys=True, indent=0).encode(), preset=9)
    ran = sum(v[0] == 0 for v in made.values())
    if '--check' in sys.argv:
        now = elixir_parity.recorded()
        if now != held:
            changed = [k for k in set(now['cases']) | set(made) if now['cases'].get(k) != made.get(k)]
            sys.exit(f'FAIL {elixir_parity.CASES.relative_to(ROOT)} is not what Elixir {version} prints: {len(changed)} examples differ (run scripts/generate-elixir-cases.py)')
        print(f'PASS {elixir_parity.CASES.relative_to(ROOT)}: what Elixir {version} prints for {len(made)} examples, {ran} of which it runs')
        return
    elixir_parity.CASES.write_bytes(data)
    print(f'wrote {elixir_parity.CASES.relative_to(ROOT)}: {len(made)} examples, {ran} run by Elixir {version}, {sum(v[0] == "unsteady" for v in made.values())} unsteady')


if __name__ == '__main__':
    main()
