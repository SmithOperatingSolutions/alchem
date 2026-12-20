#!/usr/bin/env python3
"""How much of the library the native test suites run, which may only grow.

The library's functions (library/*.alc, one per `#:` entry) are measured
one by one: a function counts as run when a program of the suites called it
at least once. A copy of native/ is made in which every function of the
library but Sys's begins by calling Sys._lc with its number; Sys._lc, which
only that copy holds, writes the number once per program to the file
ALCHEM_LIBRARY_COVER names (and does nothing where it names none). alchem
is built from that copy with the compiler given (counting), and the gate
suites (harness/suites.py, the suites of harness/fixtures.py) runs with
it, once, what it checks and what is measured besides:

- the test files of tests/fixtures, the programs of tests/programs and the
  tests of examples/kv, which that gate checks;
- the programs of tests/elixir, as Alchem and as Elixir writes them
  (programs), compared there with Elixir's answers
  (harness/elixir_programs.py): one run, for both;
- the programs of the gates nodes, tls and native_functions (gates), which
  reach what no test file can: other nodes, TLS with Python's ssl, curl
  and openssl, and libraries of C. They are gates no more: the suites run
  them, once, with the compiler built from the same copy (bare) and the
  counting alchem in place of their own, and fail as they failed.

The test files ran twice before, once for this number: the counting
alchem runs them as fast as alchem does (32 s for both, the files of
tests/fixtures on eight processors) and to the same results, so the one
run is the counted one. The nightly and requested runs run them with
alchem as it is released too (ALCHEM_EVERY_GATE).

The functions the suites cannot run on Linux are in UNREACHABLE, by name
with the reason, and are left out of the count; the gate fails where the
library holds one no more. Each module has a floor of its own in
MODULE_FLOORS, as FLOOR is the whole's: a module that runs less fails,
naming the functions of it that did not run, and FLOOR and the floors of
the modules may not be lowered or dropped against where the change left
main (held).

A function the copy calls only while Sys._lc itself writes (what it needs
to read the environment and write) counts only where a program calls it
too.

FLOOR is the share of the library's functions that run, in tenths of a
percent. A run below it fails (share_checked, which examples tries): what
the suites run is not let go. One above
it passes and says so, and the floor is moved up when it suits: it does not
fail above, so that pull requests that each raise it do not each have to
move it and then meet the others' moves. A function is run or not whatever the order the
programs run in; one whose run depends on time (a retry, a timeout) could
move the share by a tenth, which the margin allows.

    library_coverage.py COMPILER          the share, from a run of the suites of its own
    library_coverage.py COMPILER --table  and the share of each module
    library_coverage.py COMPILER --missed and the functions of each that did not run
"""
from concurrent.futures import ThreadPoolExecutor
from importlib.util import module_from_spec, spec_from_file_location
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import threads

ROOT = Path(__file__).resolve().parents[1]
REPOSITORY = ROOT.parent
FLOOR = 969
# Each module's floor, as FLOOR is the whole's (tenths of a percent): no
# module may run less, and a floor only goes up (held).
# The modules of processes, sockets and timers get one function's room
# below what the suites run, as one of their functions may run or not by
# time (a retry, a timeout); TLS three, as the servers of Python's ssl a
# machine's Python cannot set up are passed over (harness/tls.py); the
# others none. FLOOR is two tenths below the share, for the same reasons.
MODULE_FLOORS = {
    'ANSI': 1000, 'Agent': 967, 'Atom': 1000, 'Base': 1000, 'BigInt': 1000, 'Binary': 896,
    'Calendar': 1000, 'Crypto': 1000, 'Date': 1000, 'DateTime': 1000,
    'DiskStore': 970, 'Duration': 1000, 'DynamicSupervisor': 977, 'Enum': 996,
    'ErlangMath': 980, 'File': 1000, 'Function': 1000, 'Gen': 1000,
    'HTTP': 942, 'IO': 1000, 'Integer': 1000, 'JSON': 915, 'Kernel': 927,
    'Keyword': 1000, 'List': 1000, 'Logger': 1000, 'Map': 1000, 'MapSet': 920,
    'Markup': 1000, 'NIF': 1000, 'NaiveDateTime': 1000, 'Node': 987,
    'OptionParser': 800, 'Path': 1000, 'Port': 966, 'Process': 923,
    'Range': 1000, 'Regex': 975, 'Registry': 982, 'Server': 960,
    'Stream': 1000, 'String': 980, 'Supervisor': 974, 'System': 1000,
    'TCP': 907, 'TLS': 955, 'Task': 964, 'Testing': 925, 'Time': 1000,
    'UDP': 923, 'URI': 1000, 'Version': 1000, 'WebSocket': 978,
}
# The functions the suites cannot run on Linux, where the count is taken,
# and why; they are left out of it. The gate fails where the library holds
# one no more.
WINDOWS = 'Windows only: the Windows CI job runs it'
RESOLVER = 'the DNS resolver: it needs a name server on the network'
# The backend writes the operators wherever Bitwise's functions are called,
# a capture too (native-speed.alc, vs_bitwise); the entries are only what a
# call it could not write that way would reach, which no program of the
# suites makes.
INLINE = 'compiled inline wherever it is called; the entry is the fallback no program reaches'
# Enum.each over a map, Enum.concat of two lists and List.last with a
# default: the compiler writes these calls itself (List.last in
# native-options.alc), directly, piped or in a closure; the entries are the
# fallbacks no program of the suites reaches.
WRITTEN_BY_COMPILER = 'the compiler writes the call itself, directly, piped or in a closure; the entry is the fallback no program reaches'
COMPILER_ALONE = 'the compiler given a program alone takes a range, a set or a stream where it asks a list, and reaches it so; alchem refuses those, as Elixir has no clause for them'
FIRST_LANGUAGE = 'a bare built-in of the first language, no function of Elixir: alchem refuses a call of it where it stands, the compiler given a program alone still takes it'
UNREACHABLE = {
    **{f'Bitwise.{name}': INLINE for name in ('band/2', 'bor/2', 'bxor/2', 'bnot/1', 'bsl/2', 'bsr/2')},
    **{name: WRITTEN_BY_COMPILER for name in ('Enum.each/2', 'Enum.concat/2 form 4', 'List.last/2')},
    # (IO.gets is the compiler's Kernel._gets, &IO.gets/1 too.)
    'IO.gets/1': WRITTEN_BY_COMPILER,
    # (alchem gives a list to Kernel._undigits.)
    'Integer.undigits/1': COMPILER_ALONE, 'Integer.undigits/2': COMPILER_ALONE,
    **{f'Kernel.{name}': FIRST_LANGUAGE for name in ('prepend/2', 'concat/2', 'map/2', 'filter/2', 'reduce/3', 'put/3', 'get/3', 'has_key/2')},
    # (Kernel._parse_strict and _parse_head_strict, captures and options
    # bound to a name too.)
    'OptionParser.parse!/2': WRITTEN_BY_COMPILER, 'OptionParser.parse_head!/2': WRITTEN_BY_COMPILER,
    **{name: WINDOWS for name in (
    'Path._wsep/1', 'Path._wat/2', 'Path._wsub/3', 'Path._wslash/1',
    'Path._wfrom/1', 'Path._wfold/2', 'Path._wfold_at/3', 'Path._wup/1',
    'Path._wunc/3', 'Path._wnext/2', 'Path._wlast/3', 'Path._wvlen/1',
    'Path._wabs/1', 'Path._wclean/1', 'Path._wkeep/3', 'Path._wpost/2',
    'Path._wjoin/1', 'Path._wjoin_text/2', 'Path._wtrim/1', 'Path._wbase/1',
    'Path._wstrip/1', 'Path._wdir/1', 'Path._wext/1', 'Path._wext_at/2',
    'Path._wrel/2', 'Path._wrel_parts/2', 'Path._wups/2', 'Path._wsame/2',
    'Path._wtype/1', 'Path._wfull/1', 'Path._whome/0', 'Path._wsafe/1',
    'TCP._wresolve/1', 'TCP._wgot/3', 'File._wcwd/0',
    'Kernel._nif_windows_place/4', 'System._wtmp/0',
    )},
    **{name: RESOLVER for name in (
    'TCP._resolv/1', 'TCP._resolv1/3', 'TCP._words/2', 'TCP._question/3',
    'TCP._labels/3', 'TCP._past/3', 'TCP._answer/2', 'TCP._records/5',
    'TCP._ask/4', 'TCP._heard/4', 'TCP._tcpask/4', 'TCP._lookup/5',
    'TCP._dns/1', 'TCP._tryall/3',
    )},
}
HEAD = re.compile(r'#: (\S+)/(\d+)(?: form (\d+))?( exact)?(?: needs (.*))?')

# Sys._lc: on its first call, the file is opened for appending and a word
# per function number is mapped; Sys.state() + 152 holds where (-1 where
# ALCHEM_LIBRARY_COVER names no file, -2 while it writes, so that what it
# calls counts nothing).
COUNTER = '''#: _lc/1 needs state/0
  def _lc(i: integer): integer do
    s = Sys.state()
    if Sys.peek(s + 152) == 0 do
      Sys.poke(s + 152, -2)
      p = System.get_env("ALCHEM_LIBRARY_COVER", "")
      if p == "" do Sys.poke(s + 152, -1) else
        m = Sys.call(9, 0, 532480, 3, 34, -1, 0)
        Sys.poke(m, Sys.call(2, Sys.addr(p <> "\\x00"), 1089, 420))
        Sys.poke(s + 152, m)
      end
    end
    m = Sys.peek(s + 152)
    if m > 0 and i < 65536 do
      if Sys.peek(m + 8 + 8 * i) == 0 do
        Sys.poke(m + 8 + 8 * i, 1)
        Sys.poke(s + 152, -2)
        t = "#{i}\\n"
        Sys.call(1, Sys.peek(m), Sys.addr(t), byte_size(t))
        Sys.poke(s + 152, m)
      end
    end
    0
  end
'''


def functions():
    """The library's functions in the order the copy numbers them:
    (module, name/arity and form, file, line of its #: entry)."""
    found = []
    for path in sorted((ROOT / 'library').glob('*.alc')):
        for number, line in enumerate(path.read_text().split('\n'), 1):
            head = HEAD.fullmatch(line)
            if head and path.stem != 'Sys':
                form = f' form {head[3]}' if head[3] else ''
                found.append((path.stem, f'{head[1]}/{head[2]}{form}', path.name, number))
    return found


def counted(line, number):
    """A def line with the call of Sys._lc at the start of its body."""
    if line.endswith(' do'):
        return [line, f'    Sys._lc({number})']
    if line.endswith(' end') and ' do ' in line:
        head, _, body = line.partition(' do ')
        return [head + ' do', f'    Sys._lc({number})', '    ' + body[:-len(' end')], '  end']
    raise ValueError(f'a def the copy cannot count: {line}')


def handle(lines, at):
    """1 when the def at lines[at] only makes a handle (%dynamic_supervisor{at:
    d}): the compiler takes such a body as it stands, with nothing before it."""
    return lines[at].endswith(' do') and at + 2 < len(lines) and re.fullmatch(r'\s*%[a-z_]+\{.*\}', lines[at + 1]) is not None and lines[at + 2].strip() == 'end'


def instrumented(text, first):
    """A library file whose functions call Sys._lc, numbered from first; the
    number after its last; and the numbers of those that call it nowhere,
    which are not counted."""
    out, number, current, lines, calls, uncounted = [], first, None, text.split('\n'), {}, set()
    for at, line in enumerate(lines):
        head = HEAD.fullmatch(line)
        if head:
            current = number
            calls[current] = 0
            number += 1
            out.append(line + (' Sys._lc/1' if head[5] else ' needs Sys._lc/1'))
        elif line.startswith('#: struct'):
            current = None
            out.append(line)
        elif current is not None and re.match(r'\s*defp? ', line) and not handle(lines, at):
            out.extend(counted(line, current))
            calls[current] += 1
        else:
            out.append(line)
    return '\n'.join(out), number, {n for n, c in calls.items() if c == 0}


def copy(base):
    """native/ in base with the counted library, its prelude regenerated."""
    tree = base / 'native'
    shutil.copytree(ROOT, tree, ignore=shutil.ignore_patterns('build', '.cache', 'tests', '__pycache__'))
    number, uncounted = 0, set()
    for path in sorted((tree / 'library').glob('*.alc')):
        if path.stem == 'Sys':
            path.write_text(path.read_text().rstrip('\n') + '\n' + COUNTER)
        else:
            text, number, left = instrumented(path.read_text(), number)
            uncounted |= left
            path.write_text(text)
    assert number == len(functions()), (number, len(functions()))
    made = subprocess.run([sys.executable, str(tree / 'scripts/generate-prelude.py')], capture_output=True, text=True, timeout=600)
    assert made.returncode == 0, made.stdout + made.stderr
    return tree, uncounted


def build(tree, compiler, output):
    spec = spec_from_file_location('counted_build_alchem', tree / 'scripts/build-alchem.py')
    builder = module_from_spec(spec)
    spec.loader.exec_module(builder)
    builder.build(compiler, output, builder.platform_of(compiler).startswith('darwin/'))


def bare(tree, compiler, output):
    """The compiler alone, as verify-quick.py makes A1 of the source, from
    the copy: the programs it makes count."""
    spec = spec_from_file_location('counted_bootstrap', tree / 'scripts/bootstrap-alchem-compiler.py')
    bootstrap = module_from_spec(spec)
    spec.loader.exec_module(bootstrap)
    made = subprocess.run([str(compiler)], input=bootstrap.source_text('functions').encode(), capture_output=True, env={'PATH': ''}, timeout=600)
    assert (made.returncode, made.stderr) == (0, b''), ('the counting compiler', made.returncode, made.stderr[-2000:])
    output.write_bytes(made.stdout)
    output.chmod(0o700)


def counting(compiler, base):
    """alchem and the compiler alone, built from a copy of native/ in base
    whose library counts: (the alchem, the compiler, the numbers of the
    functions that are not counted)."""
    tree, uncounted = copy(base)
    alchem, alone = base / 'alchem-counting', base / 'compiler-counting'
    with ThreadPoolExecutor(1) as pool:
        made = pool.submit(build, tree, Path(compiler).resolve(), alchem)
        bare(tree, Path(compiler).resolve(), alone)
        made.result()
    return alchem, alone, uncounted


def programs(alchem, base, hits):
    """Every program of tests/elixir, run with the counting alchem and
    compared with what Elixir prints (harness/elixir_programs.py): what
    failed."""
    import elixir_programs
    env = {'PATH': '/usr/bin:/bin', 'HOME': str(base), 'ALCHEM_LIBRARY_COVER': str(hits)}
    return elixir_programs.compared(alchem, base / 'counted-programs', env)


def gates(compiler, alchem, alone, base, hits):
    """The gates whose programs reach what the suites cannot (GATES), run
    here with the counting compiler and alchem in place of their own: each
    passes or raises, as it does alone. The number of servers of tls this
    machine's Python could not set up (harness/tls.py), which the floor of
    TLS then makes no claim about (held)."""
    import native_functions
    import nodes
    import tls
    # Their programs take the file from the environment (their harness
    # passes it on), and alchem keeps what it builds apart from the cache
    # of the machine.
    if hits is not None:
        os.environ['ALCHEM_LIBRARY_COVER'] = str(hits)
    os.environ['ALCHEM_CACHE'] = str(base / 'gates-cache')
    nodes.verify(alone)
    passed_over = tls.verify(alone)
    native_functions.verify(Path(compiler).resolve(), alchem)
    return passed_over


def runs(compiler, alchem, alone, base, hits):
    """Every program of the suites, run with the counting alchem, and those
    of GATES with the counting compiler: a list of (what, status) for those
    that did not end as their suite says (a gate raises)."""
    env = {'PATH': '/usr/bin:/bin', 'HOME': str(base), 'ALCHEM_LIBRARY_COVER': str(hits)}

    def suite(folder, place):
        done = subprocess.run([str(alchem), 'test', '-jobs', str(max(1, threads.count() // 3)), folder], cwd=place, capture_output=True, text=True, env=env, timeout=3600)
        return None if done.returncode == 0 else (folder, done.returncode, done.stdout[-1500:])

    fixtures = base / 'fixtures'
    shutil.copytree(ROOT / 'tests/fixtures', fixtures / 'fixtures')
    shutil.copytree(ROOT / 'tests/programs', fixtures / 'programs')
    shutil.copytree(REPOSITORY / 'examples/kv', base / 'kv')
    with ThreadPoolExecutor(5) as pool:
        jobs = [pool.submit(suite, 'fixtures', fixtures), pool.submit(suite, 'programs', fixtures), pool.submit(suite, 'test', base / 'kv')]
        counted = pool.submit(programs, alchem, base, hits)
        gated = pool.submit(gates, compiler, alchem, alone, base, hits)
        failed = [failed for failed in (job.result() for job in jobs) if failed] + counted.result()
        return failed, gated.result()


def measured(hits, uncounted):
    """The functions counted, those of them that ran, and for each module
    (counted, ran, the names of those that did not)."""
    listed = functions()
    ran = {int(word) for word in hits.read_text().split()} if hits.exists() else set()
    modules = {}
    for number, (module, name, _, _) in enumerate(listed):
        if number not in uncounted and f'{module}.{name}' not in UNREACHABLE:
            total, run, missed = modules.get(module, (0, 0, []))
            modules[module] = (total + 1, run + (number in ran), missed + ([] if number in ran else [name]))
    return sum(m[0] for m in modules.values()), sum(m[1] for m in modules.values()), modules


def examples():
    """The floor fails where the suites run less: every function counted
    run passes; one in two, and a tenth of a percent under the floor, fail;
    and a file of hits is read as the functions it names."""
    listed = functions()
    count = len(listed)
    # The unreachable are left out of the count, run or not.
    out = {n for n, (module, name, _, _) in enumerate(listed) if f'{module}.{name}' in UNREACHABLE}
    assert len(out) == len(UNREACHABLE), (len(out), len(UNREACHABLE))
    with tempfile.TemporaryDirectory(prefix='alchem-library-coverage-') as top:
        hits = Path(top) / 'hits'
        hits.write_text(''.join(f'{n}\n' for n in range(count)))
        total, ran, _ = measured(hits, set())
        assert (total, ran) == (count - len(out), count - len(out)) and 'floor' in share_checked(total, ran)
        hits.write_text(''.join(f'{n}\n' for n in range(0, count, 2)))
        total, ran, modules = measured(hits, {1})
        assert 1 not in out and (total, ran) == (count - 1 - len(out), len([n for n in range(0, count, 2) if n not in out])) and sum(m[1] for m in modules.values()) == ran
        for total, ran, passes in ((total, ran, False), (1000, FLOOR, True), (1000, FLOOR - 1, False), (1000, FLOOR + 1, True)):
            try:
                share_checked(total, ran)
                assert passes, (total, ran)
            except AssertionError as error:
                assert not passes and 'below the floor' in str(error), (total, ran, error)


def module_examples():
    """Each module is held to its floor too: a module that runs less than
    its floor fails, naming it; one at or above passes; a module with no
    floor yet passes. A floor lowered, or dropped, against the base fails;
    one raised passes. A function listed as unreachable that the library
    no longer holds fails."""
    modules = {'A': (10, 9, ['x/1']), 'B': (4, 4, []), 'C': (3, 1, ['y/1', 'z/2'])}
    assert modules_checked(modules, {'A': 900, 'B': 1000}) == []
    said = modules_checked(dict(modules, A=(10, 8, ['x/1', 'w/0'])), {'A': 900, 'B': 1000})
    assert len(said) == 1 and said[0].startswith('A runs 8 of its 10 functions, 80.0%, below its floor of 90.0%'), said
    assert floors_lowered({'A': 900, 'B': 1000}, 814, {'A': 900, 'B': 990}, 810) == []
    lowered = floors_lowered({'A': 890}, 813, {'A': 900, 'B': 1000}, 814)
    assert sorted(lowered) == ['FLOOR is lowered from 81.4% to 81.3%', 'the floor of A is lowered from 90.0% to 89.0%', 'the floor of B is dropped'], lowered
    assert floors_held({'A': 900, 'TLS': 955}, 0) == {'A': 900, 'TLS': 955}
    assert floors_held({'A': 900, 'TLS': 955}, 3) == {'A': 900}
    assert unreachable_gone({'Path._wsep/1': 'Windows'}, [('Path', '_wsep/1', 'Path.alc', 1)]) == []
    assert unreachable_gone({'Path._gone/1': 'Windows'}, [('Path', '_wsep/1', 'Path.alc', 1)]) == ['Path._gone/1 is listed as unreachable but the library has it no more']


def modules_checked(modules, floors):
    """What is said of each module that runs less than its floor (floors:
    {module: tenths of a percent}); a module with no floor is not held."""
    said = []
    for module, (count, run, names) in sorted(modules.items()):
        if module in floors and run * 1000 // count < floors[module]:
            said.append(f'{module} runs {run} of its {count} functions, {run * 1000 // count / 10}%, below its floor of {floors[module] / 10}%: ' + ' '.join(names))
    return said


def floors_lowered(floors, floor, before, floor_before):
    """What is said of the floors lowered or dropped against those before."""
    said = [f'FLOOR is lowered from {floor_before / 10}% to {floor / 10}%'] if floor < floor_before else []
    for module, held in sorted(before.items()):
        if module not in floors:
            said.append(f'the floor of {module} is dropped')
        elif floors[module] < held:
            said.append(f'the floor of {module} is lowered from {held / 10}% to {floors[module] / 10}%')
    return said


def unreachable_gone(unreachable, listed):
    """The functions listed as unreachable that the library holds no more."""
    held = {f'{module}.{name}' for module, name, _, _ in listed}
    return [f'{name} is listed as unreachable but the library has it no more' for name in sorted(unreachable) if name not in held]


def floors_before(since):
    """(FLOOR, MODULE_FLOORS) where the change left since; None where that is
    not known (no git, no such commit), and {} for floors not kept there."""
    def git(*arguments):
        done = subprocess.run(['git', *arguments], capture_output=True, text=True, cwd=REPOSITORY)
        return done.stdout if done.returncode == 0 else None
    left = git('merge-base', since, 'HEAD')
    text = left and git('show', f'{left.strip()}:native/harness/library_coverage.py')
    if not text:
        return None
    import ast
    found = {}
    for node in ast.parse(text).body:
        if isinstance(node, ast.Assign) and len(node.targets) == 1 and getattr(node.targets[0], 'id', '') in ('FLOOR', 'MODULE_FLOORS'):
            found[node.targets[0].id] = ast.literal_eval(node.value)
    return found.get('FLOOR', 0), found.get('MODULE_FLOORS', {})


def floors_held(floors, passed_over):
    """The floors held in this run: every one, but that of TLS where servers
    of tls were passed over."""
    return {module: floor for module, floor in floors.items() if not (passed_over and module == 'TLS')}


def held(total, ran, modules, since=None, passed_over=0):
    """The floors checked, the whole and each module's, and not lowered
    against where the change left since (ALCHEM_CHANGED_SINCE, or
    origin/main): what is said of the share, or an AssertionError.

    Where this machine's Python could not set up passed_over of the servers
    of tls (harness/tls.py), the functions of TLS only those reach did not
    run: the floor of TLS is not held here, and that is said. (The jobs of
    the workflows set every one up, and hold it.)"""
    floors = floors_held(MODULE_FLOORS, passed_over)
    problems = unreachable_gone(UNREACHABLE, functions()) + modules_checked(modules, floors)
    before = floors_before(since or os.environ.get('ALCHEM_CHANGED_SINCE') or 'origin/main')
    if before:
        problems += floors_lowered(MODULE_FLOORS, FLOOR, before[1], before[0])
    assert not problems, 'library coverage:\n' + '\n'.join(problems)
    without = f' (not that of TLS: {passed_over} of its servers could not be set up here)' if passed_over else ''
    return share_checked(total, ran) + f'; {len(floors)} modules at or above their floors{without}'


def share_checked(total, ran):
    """The share of the functions counted that ran, against FLOOR: what is
    said of it, or an AssertionError below the floor."""
    share = ran * 1000 // total
    assert share >= FLOOR, f'the suites run {ran} of the library\'s {total} functions, {share / 10}%, below the floor of {FLOOR / 10}%'
    raised = f'; better than the floor, which may be moved up to {share}' if share > FLOOR else ''
    return f'the suites run {ran} of the library\'s {total} functions, {share / 10}% (floor {FLOOR / 10}%){raised}'


def verify(compiler, table=False, missed=False):
    examples()
    module_examples()
    with tempfile.TemporaryDirectory(prefix='alchem-library-coverage-') as top:
        base = Path(top).resolve()
        alchem, alone, uncounted = counting(compiler, base)
        hits = base / 'hits'
        failed, passed_over = runs(compiler, alchem, alone, base, hits)
        assert not failed, failed
        total, ran, modules = measured(hits, uncounted)
    if table or missed:
        for module, (count, run, names) in sorted(modules.items()):
            print(f'{100 * run / count:6.1f}%  {run:4}/{count:<4} {module}' + (': ' + ' '.join(names) if missed and names else ''))
    print('library coverage: ' + held(total, ran, modules, passed_over=passed_over))


if __name__ == '__main__':
    verify(Path(sys.argv[1]), '--table' in sys.argv[2:], '--missed' in sys.argv[2:])
