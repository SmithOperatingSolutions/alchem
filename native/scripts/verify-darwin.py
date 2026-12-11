#!/usr/bin/env python3
"""The gates of the compiler built for macOS (spec/darwin-arm64.md), run on
macOS on ARM64 with that compiler, a Mach-O made on Linux:

  python3 scripts/build-arm64.py --darwin --compiler build/dev/A2 \\
      --output build/dev/alchem-compiler-darwin
  build/dev/alchem-compiler-darwin < <source> > alchem-compiler-macos

usage: verify-darwin.py COMPILER [--skip-corpus] [--shard K/N] [GATE...]

ALCHEM_VERIFY_JOBS gates run at a time (3). With --shard K/N this runs the
K-th of N parts, which runners run side by side: the first part checks the
self-build and the corpus, and the gates are shared out by their time
(SECONDS).

- the compiler compiles its own source to itself, byte for byte;
- every example of the pinned compiler's references prints what that
  compiler printed, recorded in harness/corpus-cases.json.xz;
- the gates of harness/ in GATES (or those named) pass.
"""
from concurrent.futures import ThreadPoolExecutor
import hashlib
from importlib.util import module_from_spec, spec_from_file_location
import inspect
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]
HERE = ROOT / 'build' / sys.platform

# The gates of harness/ that run on macOS. Of the others that take the native
# compiler: those that cap a program's address space to make its arena
# small (RLIMIT_AS, which macOS neither lowers nor enforces), write to
# /dev/full, which macOS has not, or name files with bytes that are no UTF-8
# (APFS refuses them); time_zones (APFS ignores case), network (connecting to
# port 0 is EADDRNOTAVAIL there), tls (it fakes the year with Linux's
# tools), core_tools (it builds Linux tools), test_driver (not run there
# yet: alchem run gave a program no input on macOS until #456), and modules and gaps, whose programs of
# megabytes take the compiler for macOS past their time (spec/darwin-arm64.md),
# and elixir_parity, whose Elixir answers were recorded on Linux (the file
# examples' errors are Linux's).
GATES = ['atoms', 'binary', 'boolean_library', 'changed', 'clauses', 'closures', 'commands', 'comprehensions', 'core_modules', 'crypto',
         'described',
         'diskstore', 'front_end', 'equality', 'exceptions', 'facts', 'failures', 'fetch', 'fixtures', 'floats', 'forms', 'gen', 'generics', 'graphemes',
         'inference', 'inspection', 'json_library', 'library', 'lists', 'literals', 'long_bodies', 'lsp', 'macros', 'maps', 'module_tests', 'native_functions',
         'nil_forms', 'nodes', 'operators', 'options', 'ordering', 'packages', 'parsing', 'past_limit', 'patterns', 'pipes', 'processes',
         'programs', 'protocols', 'ranges', 'refusals', 'regex', 'replaced', 'sets', 'sigils', 'speed', 'statements', 'streams', 'string_case',
         'templates', 'testing', 'traces', 'type_words', 'wide', 'written']


# What each gate took, in seconds, on a runner of macos-15 running three at a
# time; a gate not named takes about 30. SECONDS['corpus'] is the corpus, which
# the parts share, and SECONDS['self_build'] the first part's self-build.
SECONDS = {'corpus': 650, 'self_build': 60, 'fixtures': 588, 'changed': 434, 'core_modules': 407, 'front_end': 403,
           'past_limit': 248, 'ordering': 213, 'described': 201, 'programs': 197, 'lists': 138, 'nodes': 136,
           'processes': 103, 'type_words': 96, 'graphemes': 81, 'regex': 64, 'library': 62, 'binary': 62,
           'commands': 51, 'speed': 45, 'maps': 41, 'fetch': 40, 'gen': 34, 'testing': 32, 'nil_forms': 32,
           'boolean_library': 29, 'string_case': 24, 'failures': 22, 'long_bodies': 20, 'crypto': 18,
           'macros': 15, 'streams': 14, 'options': 11, 'sets': 11, 'clauses': 11, 'comprehensions': 10,
           'written': 10, 'diskstore': 10, 'refusals': 9, 'json_library': 9, 'floats': 9, 'replaced': 6,
           'sigils': 5, 'operators': 4, 'generics': 4, 'inference': 4, 'protocols': 3, 'exceptions': 3,
           'closures': 3, 'templates': 3, 'patterns': 3, 'pipes': 3, 'lsp': 2, 'parsing': 2, 'equality': 2,
           'literals': 2, 'packages': 2, 'ranges': 1, 'forms': 1, 'atoms': 1, 'statements': 1, 'wide': 0,
           'inspection': 0, 'facts': 0, 'module_tests': 0, 'traces': 0, 'native_functions': 30}


def shard(names, k, n):
    """The gates of the k-th of n parts (from 1): each gate, the longest first,
    goes to the part with the least time so far, the first starting with the
    corpus."""
    missing = [name for name in names if name not in SECONDS]
    assert not missing, f'SECONDS has no time for {missing}: the parts of CI are shared out by it'
    # Every part runs a share of the corpus (corpus()), and the first the
    # self-build as well.
    load = [SECONDS['corpus'] // n] * n
    load[0] += SECONDS['self_build']
    parts = [[] for _ in range(n)]
    for name in sorted(names, key=lambda g: (-SECONDS[g], g)):
        i = load.index(min(load))
        parts[i].append(name)
        load[i] += SECONDS[name]
    return [g for g in names if g in parts[k - 1]]


def load(path, name):
    spec = spec_from_file_location(name, path)
    module = module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def self_build(compiler):
    source = load(ROOT / 'scripts/build-arm64.py', 'build_arm64').source(sys.platform == 'darwin', sys.platform == 'darwin')
    made = subprocess.run([str(compiler)], input=source, capture_output=True, timeout=600)
    assert made.returncode == 0 and made.stdout == compiler.read_bytes(), ('self-build', made.returncode, made.stderr[:200])
    print(f'PASS self-build: {len(source):,} source bytes -> {len(made.stdout):,} bytes, identical')


def corpus(compiler, k=1, n=1):
    """The examples of the pinned compiler's references, each built by the
    native compiler, print what the pinned compiler printed for them,
    recorded in harness/corpus-cases.json.xz by
    scripts/generate-corpus-cases.py (no Go is needed here)."""
    examples = load(ROOT / 'scripts/upstream-examples.py', 'upstream_examples')
    departures = load(ROOT / 'scripts/elixir_departures.py', 'elixir_departures')
    recorder = load(ROOT / 'scripts/generate-corpus-cases.py', 'generate_corpus_cases')
    held = recorder.recorded()
    # The k-th of n parts runs every n-th example from the k-th.
    # An example that calls a function whose result follows Elixir where the
    # pinned compiler's does not ({:ok, agent} = Agent.start(...)) is built
    # through alchem and compared with Elixir by harness/elixir_parity.py.
    cases = recorder.chosen(held['cases'], examples, departures)[k - 1::n]
    # The programs are built and run in directories of their own under HERE,
    # which nothing before this makes now that no pinned compiler is built.
    HERE.mkdir(parents=True, exist_ok=True)
    counted, refused, failures = recorder.compared(cases, compiler, HERE, examples.env, departures)
    for line in failures:
        print('FAIL ' + line)
    assert not failures, f'{len(failures)} of {counted} examples differ'
    # An example the pinned compiler refused is not compared: with nothing
    # compared the record is at fault.
    assert counted > 800 // n, f'only {counted} examples run'
    print(f'PASS corpus: {counted} examples print what the pinned compiler ({held["version"]}) printed (or, where Alchem follows Elixir, Elixir does: scripts/elixir_departures.py), {refused} it refused standalone')


def gate(compiler, name):
    """One gate of harness/, in this process."""
    # macOS keeps the signature it checked for a file, and kills a program
    # written over one that ran: what a gate writes is a new file, with the
    # mode the old one had.
    write = Path.write_bytes

    def fresh(path, data):
        try:
            mode = path.stat().st_mode
            path.unlink()
        except FileNotFoundError:
            mode = None
        made = write(path, data)
        if mode is not None:
            path.chmod(mode & 0o7777)
        return made
    Path.write_bytes = fresh
    # The temporary directory by its real path (/var is a link on macOS):
    # a program gives paths relative to its working directory as getcwd has it.
    tempfile.tempdir = os.path.realpath(tempfile.gettempdir())
    sys.path.insert(0, str(ROOT / 'harness'))
    module = load(ROOT / 'harness' / f'{name}.py', name)
    import ahead
    passed = ahead.install(compiler, name, module) if sys.platform == 'linux' and name not in ALONE else None
    module.verify(compiler)
    if passed:
        passed()


# Gates with timeouts of their own, too short on a runner of three cores busy
# with two other gates (a node waits two seconds for another's answer): they
# run after the others, one at a time.
ALONE = {'long_bodies', 'nodes'}


def gates(compiler, names, jobs):
    """The gates, each in a process of its own, jobs at a time, then those of ALONE."""
    def run(name):
        start = time.time()
        done = subprocess.run([sys.executable, __file__, str(compiler), '--gate', name], capture_output=True, text=True)
        return name, done.returncode, time.time() - start, (done.stdout + done.stderr).strip()
    failed = []
    for batch, width in [([n for n in names if n not in ALONE], jobs), ([n for n in names if n in ALONE], 1)]:
        with ThreadPoolExecutor(width) as pool:
            for name, status, seconds, said in pool.map(run, batch):
                if status:
                    failed.append(name)
                    print(f'FAIL {name} ({seconds:.0f} s)\n{said[-3000:]}', flush=True)
                else:
                    print(f'PASS {name} ({seconds:.0f} s)', flush=True)
    assert not failed, f'gates failed: {" ".join(failed)}'


def main():
    args = sys.argv[1:]
    compiler = Path(args.pop(0)).resolve()
    if args[:1] == ['--gate']:
        gate(compiler, args[1])
        return
    skip = '--skip-corpus' in args
    k, n = 1, 1
    if '--shard' in args:
        at = args.index('--shard')
        k, n = map(int, args[at + 1].split('/'))
        assert 1 <= k <= n, args[at + 1]
        del args[at:at + 2]
    jobs = int(os.environ.get('ALCHEM_VERIFY_JOBS', '3'))
    names = [a for a in args if a != '--skip-corpus'] or GATES
    assert all(g in GATES for g in names), [g for g in names if g not in GATES]
    without = os.environ.get('ALCHEM_VERIFY_WITHOUT', '').split(',')
    for name in names:
        if name in without:
            print(f'LEFT OUT {name}: it is not for this system')
    names = shard([name for name in names if name not in without], k, n)
    if k == 1:
        self_build(compiler)
    if not skip:
        corpus(compiler, k, n)
    gates(compiler, names, jobs)


if __name__ == '__main__':
    main()
