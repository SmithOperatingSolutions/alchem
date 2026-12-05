#!/usr/bin/env python3
"""Record what Elixir prints for each program of tests/elixir, for the gate
harness/elixir_programs.py. Not used by normal builds; needs Elixir (mise
install elixir, or erlef/setup-beam).

    generate-elixir-programs.py [--check] [ELIXIR]

tests/elixir holds programs written twice: NAME.alc, as Alchem writes it,
and NAME.exs, the same program as Elixir writes it. Elixir runs NAME.exs in
an empty directory of its own, twice; what it prints on standard output is
written to NAME.stdout, and a status other than 0 to NAME.status. A program
whose output is not the same both times is refused: nothing compared may
depend on the moment. With --check nothing is written: it ends 1 when a
recording is not what this Elixir prints.
"""
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
PROGRAMS = ROOT / 'tests/elixir'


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


def main():
    args = [a for a in sys.argv[1:] if a != '--check']
    check = '--check' in sys.argv[1:]
    elixir = args[0] if args else shutil.which('elixir')
    if not elixir:
        raise SystemExit('elixir is not on the path')
    wrong = []
    for script in sorted(PROGRAMS.glob('*.exs')):
        if not script.with_suffix('.alc').exists():
            raise SystemExit(f'{script.name} has no {script.stem}.alc')
        first, second = answer(elixir, script), answer(elixir, script)
        if first != second:
            raise SystemExit(f'{script.name} prints otherwise each time it is run: {differs(first, second)}')
        stdout, status = first
        recorded = (script.with_suffix('.stdout').read_bytes() if script.with_suffix('.stdout').exists() else None,
                    int(script.with_suffix('.status').read_text()) if script.with_suffix('.status').exists() else 0)
        if recorded == (stdout, status):
            continue
        wrong.append(script.stem)
        if check:
            print(f'{script.name}: {differs(recorded, (stdout, status))}')
        if not check:
            script.with_suffix('.stdout').write_bytes(stdout)
            if status:
                script.with_suffix('.status').write_text(f'{status}\n')
            else:
                script.with_suffix('.status').unlink(missing_ok=True)
    for program in sorted(PROGRAMS.glob('*.alc')):
        if not program.with_suffix('.exs').exists():
            raise SystemExit(f'{program.name} has no {program.stem}.exs')
    if check and wrong:
        raise SystemExit(f'not what Elixir prints: {", ".join(wrong)}; run scripts/generate-elixir-programs.py')
    print(f'{"checked" if check else "recorded"} {len(list(PROGRAMS.glob("*.exs")))} programs' + (f', {len(wrong)} written' if wrong and not check else ''))


if __name__ == '__main__':
    main()
