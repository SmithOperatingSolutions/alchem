#!/usr/bin/env python3
"""The examples of the syntax and library references, and how each is run,
for the corpus (harness/corpus.py), the macOS runners
(scripts/verify-darwin.py, corpus) and the Windows compiler
(scripts/windows-examples.py).

    generate-corpus-cases.py --check C   compare compiler C with the record

harness/corpus-cases.json.xz holds the examples the corpus runs (cases,
their names in names), each one's answer, Elixir's or the compiler's own
(scripts/record-held-cases.py corpus records them), and the examples it
does not run (others, [name, text]): those of the references the compiler
alone is not given, and those whose result follows Elixir where the pinned
compiler's did not, which harness/elixir_parity.py compares with Elixir.
The examples themselves were taken from the pinned compiler's references
once and are not taken again.

--check runs the comparison here, on Linux, with the native compiler C (a
compiler that reads a program on standard input, build/dev/A2): what the
macOS runners check, on this machine. It ends 1 when an example differs.
"""
from concurrent.futures import ThreadPoolExecutor
import errno
import json
import lzma
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]
CASES = ROOT / 'harness/corpus-cases.json.xz'


def recorded():
    """The recording: {'cases', 'names', 'others', 'answers', 'source',
    'differing', 'refused', ...} (scripts/record-held-cases.py)."""
    return json.loads(lzma.decompress(CASES.read_bytes()))


def examples():
    """(name, text) of every example of the references, those the corpus
    runs and the others."""
    held = recorded()
    return list(zip(held['names'], held['cases'])) + [tuple(other) for other in held['others']]


def wanted(held):
    """What each example the corpus runs is held to: [status, output], or
    None for one the compiler refuses (record-held-cases.py verify)."""
    return {**held['answers'], **held['differing'], **{n: None for n in held['refused']}}


def run(command, source, stdin, here, env):
    """['ran', status, stdout, stderr] of a program in an empty directory of
    its own, whose temporary files are shown as /tmp; built from standard
    input by command when stdin, else run by command with its file."""
    with tempfile.TemporaryDirectory(dir=here) as d:
        tmp = d + '/tmp'
        os.mkdir(tmp)
        program = Path(d) / 'p'
        if stdin:
            made = subprocess.run(command, input=source.encode(), capture_output=True, timeout=120)
            if made.returncode:
                return ['reject', made.returncode, '', made.stderr.decode('utf8', 'replace')]
            program.write_bytes(made.stdout)
            program.chmod(0o700)
            command = [str(program)]
        else:
            (Path(d) / 'p.alc').write_text(source)
            command = command + [d + '/p.alc']
        for attempt in range(50):
            try:
                r = subprocess.run(command, capture_output=True, timeout=120, stdin=subprocess.DEVNULL, cwd=d, env=dict(env, TMPDIR=tmp))
                break
            except subprocess.TimeoutExpired:
                return ['timeout', 0, '', '']
            except OSError as error:
                # Another thread's fork may still hold the file open for writing.
                if error.errno != errno.ETXTBSY or attempt == 49:
                    raise
                time.sleep(0.01)
        return ['ran', r.returncode, r.stdout.decode('utf8', 'replace').replace(tmp, '/tmp'), r.stderr.decode('utf8', 'replace').replace(tmp, '/tmp')]


def compared(compiler, here, k=1, n=1, jobs=8):
    """(counted, failures) of the compiler against the recording, for the
    k-th of n parts (every n-th example from the k-th), as the macOS
    runners count them: each example's status and output (or its being
    refused) is what the recording holds."""
    held = recorded()
    want = wanted(held)
    numbers = list(range(len(held['cases'])))[k - 1::n]
    with ThreadPoolExecutor(jobs) as pool:
        got = list(pool.map(lambda i: run([str(compiler)], held['cases'][i], True, here, dict(os.environ)), numbers))
    failures = []
    for i, r in zip(numbers, got):
        answer = None if r[0] == 'reject' else [r[1], r[2]]
        if r[0] == 'timeout' or answer != want[str(i)]:
            failures.append(f'{held["names"][i]}: {r[0]} {r[1]} wanted {str(want[str(i)])[:80]!r} got {r[2][:80]!r} {r[3][:120]!r}')
    return len(numbers), failures


def main():
    if sys.argv[1:2] != ['--check'] or len(sys.argv) != 3:
        raise SystemExit(__doc__)
    here = ROOT / 'build/dev'
    here.mkdir(parents=True, exist_ok=True)
    counted, failures = compared(Path(sys.argv[2]).resolve(), here)
    for line in failures:
        print('FAIL ' + line)
    print(f'{counted - len(failures)} of {counted} examples give what harness/corpus-cases.json.xz holds')
    sys.exit(1 if failures else 0)


if __name__ == '__main__':
    main()
