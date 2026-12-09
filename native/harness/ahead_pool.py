"""The compile pool of harness/ahead.py ends with the gate's process.

A gate's process that had printed PASS sometimes never ended: its pool,
given shutdown(wait=False), was still closing when the interpreter ended,
and concurrent.futures' exit hook failed on the pool's closed pipe ("Bad
file descriptor" in _python_exit) and left the process waiting. ahead.py now
ends the pool itself before the interpreter does. Each case here is a small
gate process with its pool busy, given a stand-in compiler (a shell script),
and must end within a few seconds: after passing, after failing, after
exiting early, and with compiles that would run far longer than the gate.
"""
import os
import signal
from pathlib import Path
import subprocess
import sys
import tempfile
import time

HARNESS = Path(__file__).resolve().parent

# What the stand-in gate does once its pool is busy: kept is where ahead.py
# writes what the gate asked for.
GATE = '''
import sys, subprocess, time, types
from pathlib import Path
sys.path.insert(0, {harness!r})
import ahead
if __name__ == '__main__':
    ahead.KEPT = Path({kept!r})
    ahead.GRACE = 1
    compiler, ending = sys.argv[1], sys.argv[2]
    m = types.ModuleType('g')
    m.RUNS = [('defmodule M%d do end' % i,) for i in range(200)]
    passed = ahead.install(compiler, 'pool_case', m, workers=3)
    done = subprocess.run([compiler], input=b'defmodule M0 do end', capture_output=True, env={{'PATH': ''}}, timeout=60)
    assert done.returncode == 0, done
    print('PASS pool_case', flush=True)
    # Every worker is then busy with a compile the gate never asks for.
    time.sleep(0.5)
    if ending == 'passed':
        passed()
    elif ending == 'raised':
        raise SystemExit('FAIL pool_case')
    elif ending == 'exited':
        sys.exit(0)
'''


def case(d, compiler, ending, limit):
    started = time.monotonic()
    gate = subprocess.Popen([sys.executable, str(d / 'gate.py'), str(compiler), ending],
                            stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, start_new_session=True)
    try:
        out, err = gate.communicate(timeout=limit)
    except subprocess.TimeoutExpired:
        os.killpg(gate.pid, signal.SIGKILL)
        gate.communicate()
        return f'{compiler.name} {ending}: did not end within {limit}s'
    finally:
        # Compiles a worker was ended in the middle of are ended too.
        try:
            os.killpg(gate.pid, signal.SIGKILL)
        except OSError:
            pass
    took = time.monotonic() - started
    if 'PASS pool_case' not in out:
        return f'{compiler.name} {ending}: no PASS, exit {gate.returncode}: {err[-400:]}'
    if 'Bad file descriptor' in err or 'Exception ignored' in err or 'did not end' in err:
        return f'{compiler.name} {ending}: {err[-400:]}'
    return None if took < limit else f'{compiler.name} {ending}: took {took:.1f}s'


def verify(compiler=None):
    failures = []
    runs = 0
    with tempfile.TemporaryDirectory(prefix='alchem-ahead-pool-') as d:
        d = Path(d)
        (d / 'gate.py').write_text(GATE.format(harness=str(HARNESS), kept=str(d / 'kept')))
        quick = d / 'quick'
        quick.write_text('#!/bin/sh\n/bin/cat >/dev/null\n/bin/sleep 0.05\necho ok\n')
        # A compile that runs far past the gate: its worker is ended, not waited for.
        slow = d / 'slow'
        # The gate's own compile (M0) is answered at once.
        slow.write_text('#!/bin/sh\ntext=$(/bin/cat)\nif [ "$text" = "defmodule M0 do end" ]; then echo ok; exit 0; fi\nexec /bin/sleep 120\n')
        for path in (quick, slow):
            path.chmod(0o755)
        for _ in range(4):
            for compiler_ in (quick, slow):
                for ending in ('passed', 'raised', 'exited'):
                    runs += 1
                    failure = case(d, compiler_, ending, 20)
                    if failure:
                        failures.append(failure)
    if failures:
        raise SystemExit('FAIL ahead_pool:\n' + '\n'.join(failures))
    print(f'PASS ahead_pool: {runs} gate processes with a busy compile pool ended promptly, after passing, failing and exiting early, with quick compiles and compiles that outlast the gate')


if __name__ == '__main__':
    verify()
