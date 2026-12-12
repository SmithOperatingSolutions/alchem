#!/usr/bin/env python3
"""The programs of harness/written-cases.json.xz, each built by the Linux
x86-64 alchem and run, both on the interpreter (emu-run): every one must give
the status and output the written gate holds it to (Elixir's, or alchem's
own where it is no Elixir program), and what alchem wrote on standard error.

    check.py ALCHEM [COUNT]

ALCHEM is the Linux x86-64 alchem (build.sh makes it, as web/alchem); with
COUNT only the first COUNT programs. emu-run is built first.
"""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import json
import lzma
import os
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
EMU = HERE / 'emu/target/release/emu-run'


def bounded(command, cwd):
    """A command under the memory and time caps of scripts/bounded.py."""
    return subprocess.run([sys.executable, str(ROOT / 'scripts/bounded.py'), '--memory', '3G', '--seconds', '300', *command],
                          capture_output=True, text=True, errors='replace', cwd=cwd, stdin=subprocess.DEVNULL)


def one(alchem, case):
    """None where the program gives what it is held to; else at which stage
    it did not, and what it gave."""
    with tempfile.TemporaryDirectory(prefix='alchem-playground-') as d:
        (Path(d) / 'm.alc').write_text(case['source'])
        built = bounded([str(EMU), '--file', 'm.alc=/work/m.alc', '--out', f'/work/m={d}/m', str(alchem), 'build', '-o', 'm', 'm.alc'], d)
        if not (Path(d) / 'm').exists():
            got = [built.returncode, built.stdout, built.stderr.replace('/work/', '')]
            return None if got == case['result'] else ('build', got)
        os.chmod(Path(d) / 'm', 0o755)
        ran = bounded([str(EMU), str(Path(d) / 'm')], d)
        got = [ran.returncode, ran.stdout, ran.stderr.replace('/work/', '')]
        return None if got == case['result'] else ('run', got)


def main(alchem, count=None):
    subprocess.run(['cargo', 'build', '--release', '--offline'], cwd=HERE / 'emu', check=True)
    held = json.loads(lzma.decompress((ROOT / 'harness/written-cases.json.xz').read_bytes()))
    wanted = {**held['answers'], **held['differing']}
    cases = [{'source': source, 'result': (wanted[str(n)] or [1, '']) + [held['stderr'].get(str(n), '')]} for n, source in enumerate(held['cases'])][:count]
    with ThreadPoolExecutor(3) as pool:
        found = list(pool.map(lambda case: one(Path(alchem).resolve(), case), cases))
    bad = [(k, f) for k, f in enumerate(found) if f]
    for k, (stage, got) in bad[:20]:
        print(f'--- program {k}, at its {stage}: {got!r:.400}\n    wanted {cases[k]["result"]!r:.400}')
    print(f'{len(cases) - len(bad)} of {len(cases)} programs built and run on the interpreter give what the written gate holds them to')
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else None))
