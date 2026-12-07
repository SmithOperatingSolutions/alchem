#!/usr/bin/env python3
"""Regenerate harness/corpus-cases.json.xz: the examples of the pinned
compiler's syntax and library references (scripts/upstream-examples.py,
cases()) and what the pinned compiler printed for each. Not used by normal
builds.

    generate-corpus-cases.py             record (Go and the module cache)
    generate-corpus-cases.py --check C   compare compiler C with the record

The corpus of scripts/verify-darwin.py reads this file: each example, built
by the native compiler, must print what the pinned compiler printed, or
where Alchem follows Elixir what Elixir prints (scripts/elixir_departures.py,
agrees). An example the pinned compiler refused standalone (a status other
than 0) is kept with its status and not compared. Recording needs Go and
the module cache (mise run fetch), to build the pinned compiler and read its
documentation; the gates need neither.

--check runs the comparison here, on Linux, with the native compiler C (a
compiler that reads a program on standard input, build/dev/A2): what the
macOS runners check, on this machine. It ends 1 when an example differs.
"""
from concurrent.futures import ThreadPoolExecutor
import errno
from importlib.util import module_from_spec, spec_from_file_location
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


def load(path, name):
    spec = spec_from_file_location(name, path)
    module = module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def recorded():
    """{'version': the pinned compiler's, 'cases': [[name, source, status, stdout]]}."""
    return json.loads(lzma.decompress(CASES.read_bytes()))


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


def compared(cases, compiler, here, env, departures, jobs=8):
    """(counted, refused, failures) of the native compiler against the record,
    as scripts/verify-darwin.py's corpus counts them."""
    with ThreadPoolExecutor(jobs) as pool:
        got = list(pool.map(lambda c: run([str(compiler)], c[1], True, here, env), cases))
    counted = refused = 0
    failures = []
    for (name, _, status, stdout), r in zip(cases, got):
        if status != 0:
            refused += 1  # the pinned compiler refused it standalone
            continue
        counted += 1
        # Where Alchem follows Elixir, the pinned compiler's output differs.
        if r[1] != 0 or not departures.agrees(stdout.encode(), r[2].encode(), name):
            failures.append(f'{name}: {r[0]} {r[1]} wanted {stdout[:80]!r} got {r[2][:80]!r} {r[3][:120]!r}')
    return counted, refused, failures


def chosen(cases, examples, departures):
    """The examples compared: not those the compiler alone is not given
    (DROPPED), nor those whose result follows Elixir where the pinned
    compiler's does not (elixir_departures.started), which
    harness/elixir_parity.py compares with Elixir."""
    return [c for c in cases if '/'.join(c[0].split('/')[:2]) not in examples.DROPPED and not departures.started(c[1])]


def main():
    examples = load(ROOT / 'scripts/upstream-examples.py', 'upstream_examples')
    departures = load(ROOT / 'scripts/elixir_departures.py', 'elixir_departures')
    here = ROOT / 'build/dev'
    here.mkdir(parents=True, exist_ok=True)
    if sys.argv[1:2] == ['--check']:
        held = recorded()
        cases = chosen(held['cases'], examples, departures)
        counted, refused, failures = compared(cases, Path(sys.argv[2]).resolve(), here, examples.env, departures)
        for line in failures:
            print('FAIL ' + line)
        print(f'{counted - len(failures)} of {counted} examples print what the pinned compiler ({held["version"]}) printed, or Elixir where Alchem follows it; {refused} it refused standalone')
        sys.exit(1 if failures else 0)
    # The pinned compiler under scripts/limited, as upstream-examples.py runs it.
    examples.build_upstream()
    pinned = examples.UP
    cases = examples.cases()
    with ThreadPoolExecutor(8) as pool:
        wanted = list(pool.map(lambda c: run([str(pinned), 'run'], c[1], False, here, examples.env), cases))
    rows = [[name, source, r[1], r[2]] for (name, source), r in zip(cases, wanted)]
    CASES.write_bytes(lzma.compress(json.dumps({'version': examples.reference.version(), 'cases': rows}, ensure_ascii=False, separators=(',', ':')).encode(), preset=9))
    print(f'wrote {CASES.relative_to(ROOT)}: {len(rows)} examples, {sum(r[2] != 0 for r in rows)} refused standalone')


if __name__ == '__main__':
    main()
