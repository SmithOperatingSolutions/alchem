#!/usr/bin/env python3
"""Record what Elixir prints for each program of tests/elixir, for the gate
harness/elixir_programs.py. Not used by normal builds; needs Elixir (mise
install elixir, or erlef/setup-beam).

    generate-elixir-programs.py [--check] [--all] [ELIXIR]

tests/elixir holds programs written twice: NAME.alc, as Alchem writes it,
and NAME.exs, the same program as Elixir writes it. Elixir runs NAME.exs in
an empty directory of its own, twice; what it prints on standard output is
written to NAME.stdout, and a status other than 0 to NAME.status. A program
whose output is not the same both times is refused: nothing compared may
depend on the moment. So is one Elixir does not compile, unless
harness/elixir_programs.py names it (REFUSED). With --check nothing is written: it ends 1 when a
recording is not what this Elixir prints.

The programs run in parallel. Without --check, a program is skipped when
its NAME.exs, NAME.stdin, recorded answer and the Elixir that recorded it
are what they were at its last recording here: build/elixir-programs.json,
untracked, holds a digest of each. --all runs every program regardless;
--check always does.
"""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
PROGRAMS = ROOT / 'tests/elixir'
CACHE = ROOT / 'build/elixir-programs.json'
sys.path.insert(0, str(ROOT / 'harness'))
import elixir_programs


def answer(elixir, script):
    with tempfile.TemporaryDirectory(prefix='alchem-elixir-program-') as d:
        shutil.copy(script, Path(d) / script.name)
        # NAME.stdin, where there is one, is what the program reads.
        given = script.with_suffix('.stdin')
        done = subprocess.run([elixir, script.name], cwd=d, capture_output=True, timeout=300, input=given.read_bytes() if given.exists() else b'')
        return done.stdout, done.returncode


def differs(a, b):
    """Where two (output, status) pairs part: the statuses, and the first
    line that differs, for the message."""
    lines = [(x, y) for x, y in zip((a[0] or b'').split(b'\n'), (b[0] or b'').split(b'\n')) if x != y][:1]
    return f'status {a[1]} and {b[1]}, first differing line {lines}, {len(a[0] or b"")} and {len(b[0] or b"")} bytes'


def version(elixir):
    """What names the Elixir that records: its version and its OTP's."""
    done = subprocess.run([elixir, '--version'], capture_output=True, timeout=120)
    return done.stdout + done.stderr


def recorded_of(script):
    return (script.with_suffix('.stdout').read_bytes() if script.with_suffix('.stdout').exists() else None,
            int(script.with_suffix('.status').read_text()) if script.with_suffix('.status').exists() else 0)


def digest(script, named, recorded):
    """The digest of what a recording depends on and what it holds."""
    h = hashlib.sha256()
    given = script.with_suffix('.stdin')
    for part in (named, script.read_bytes(), given.read_bytes() if given.exists() else b'', recorded[0] or b'', str(recorded[1]).encode()):
        h.update(len(part).to_bytes(8, 'little') + part)
    return h.hexdigest()


def main():
    args = [a for a in sys.argv[1:] if a not in ('--check', '--all')]
    check = '--check' in sys.argv[1:]
    every = check or '--all' in sys.argv[1:]
    elixir = args[0] if args else shutil.which('elixir')
    if not elixir:
        raise SystemExit('elixir is not on the path')
    scripts = sorted(PROGRAMS.glob('*.exs'))
    for script in scripts:
        if not script.with_suffix('.alc').exists():
            raise SystemExit(f'{script.name} has no {script.stem}.alc')
    named = version(elixir)
    try:
        cache = {} if every else json.loads(CACHE.read_text())
    except (OSError, ValueError):
        cache = {}
    todo = [s for s in scripts if every or cache.get(s.stem) != digest(s, named, recorded_of(s))]

    def run(script):
        return script, answer(elixir, script), answer(elixir, script)
    with ThreadPoolExecutor(os.cpu_count() or 4) as pool:
        results = list(pool.map(run, todo))
    wrong = []
    unsteady = [f'{script.name} prints otherwise each time it is run: {differs(first, second)}' for script, first, second in results if first != second]
    if unsteady:
        raise SystemExit('\n'.join(unsteady))
    never = elixir_programs.unrun({script.stem: first for script, first, _ in results})
    if never:
        raise SystemExit(f'Elixir does not run {", ".join(never)}: nothing is printed and the status is not 0')
    for script, first, _ in results:
        stdout, status = first
        recorded = recorded_of(script)
        if recorded != (stdout, status):
            wrong.append(script.stem)
            if check:
                print(f'{script.name}: {differs(recorded, (stdout, status))}')
            else:
                script.with_suffix('.stdout').write_bytes(stdout)
                if status:
                    script.with_suffix('.status').write_text(f'{status}\n')
                else:
                    script.with_suffix('.status').unlink(missing_ok=True)
        if not check:
            cache[script.stem] = digest(script, named, recorded_of(script))
    if not check:
        cache = {k: v for k, v in cache.items() if (PROGRAMS / f'{k}.exs').exists()}
        CACHE.parent.mkdir(parents=True, exist_ok=True)
        CACHE.write_text(json.dumps(cache, sort_keys=True))
    for program in sorted(PROGRAMS.glob('*.alc')):
        if not program.with_suffix('.exs').exists():
            raise SystemExit(f'{program.name} has no {program.stem}.exs')
    if check and wrong:
        raise SystemExit(f'not what Elixir prints: {", ".join(wrong)}; run scripts/generate-elixir-programs.py')
    print(f'{"checked" if check else "recorded"} {len(scripts)} programs' + (f', {len(scripts) - len(todo)} unchanged since their last recording' if len(todo) < len(scripts) else '') + (f', {len(wrong)} written' if wrong and not check else ''))


if __name__ == '__main__':
    main()
