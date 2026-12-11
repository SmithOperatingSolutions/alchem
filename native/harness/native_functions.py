#!/usr/bin/env python3
"""A program calls the functions of a C library as an Elixir program calls
a NIF's (spec/alchem-native.md).

tests/native/conform.c is a library written against nif/alchem_nif.h with a
function for each type an argument or a result may have; conform.exs loads
it with :erlang.load_nif and declares each function with a @spec, as Elixir
writes a module of native functions, and conform.stdout is what Elixir
prints for it when the same source is built for the BEAM (ALCHEM_NIF_BEAM).
The system's C compiler builds the library; alchem conform.exs must print
the same. Where Elixir is installed with its erl_nif.h, it is asked too,
so that conform.stdout stays what Elixir prints.

A library that is not there, one whose function has other types than its
@spec, and one without the function fail in the program with the reason.
A program that loads no library is the static executable it was.

The callback example of spec/alchem-native.md runs as written, with
NIF.callback in a module of another file; alchem fmt formats modules of
native functions and keeps their @specs; and a native function of no
arguments stands in a file of two modules.
"""
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]
TESTS = ROOT / 'tests/native'
HEADER = ROOT / 'nif'

HEAD = '''defmodule Small do
  @on_load :load

  def load do
    :erlang.load_nif(~c"./%s", 0)
  end

  @spec add(%s) :: integer
  def add(_a, _b), do: :erlang.nif_error(:nif_not_loaded)

  @spec %s(integer) :: integer
  def %s(_a), do: :erlang.nif_error(:nif_not_loaded)
end

IO.puts("before")
IO.puts(Small.%s)
'''
SMALL = '''#include "alchem_nif.h"
static int64_t add(alchem_env *env, int64_t a, int64_t b) { return a + b; }
static int64_t twice(alchem_env *env, int64_t a) { return a * 2; }
static const alchem_nif_entry entries[] = {{"add", "ii:i", add}, {"twice", "i:i", twice}};
ALCHEM_NIF_INIT(Elixir.Small, entries)
'''
BUILT = '''defmodule Small do
  @on_load :load

  def load do
    NIF.load("./small")
  end

  @spec add(integer, integer) :: integer
  def add(_a, _b), do: NIF.error(:nif_not_loaded)

  def main do
    IO.puts(add(40, 2))
  end
end
'''
PLAIN = '''defmodule Plain do
  def main do
    IO.puts("plain")
  end
end
'''
# (library, the types of add, the other function, the call, status, standard output, what standard error holds)
FAILING = [
    ('small', 'integer, integer', 'twice', 'add(40, 2)', 0, b'before\n42\n', ''),
    ('absent', 'integer, integer', 'twice', 'add(40, 2)', 1, b'before\n', 'Failed to load NIF library ./absent: '),
    ('small', 'integer, float', 'twice', 'add(40, 2.0)', 1, b'before\n', 'the native function add of Elixir.Small is declared ii:i by its library, and if:i by its @spec'),
    ('small', 'integer, integer', 'thrice', 'thrice(2)', 1, b'before\n', 'the native function thrice of Elixir.Small is not loaded'),
    ('small', 'integer, pid', 'twice', 'add(40, 2)', 1, b'', ':8:3: unsupported syntax: the @spec of the native function add writes pid: a native function takes and gives integers'),
    # Past 31 arguments, or 8 floats, the registers and the room of the
    # stack it is given (alchem_nif.h's 32 words, its alchem_env one).
    ('small', ', '.join(['integer'] * 32), 'twice', 'add(40, 2)', 1, b'', ':8:3: unsupported syntax: the native function add takes 32 arguments, and a native function takes at most 31'),
    ('small', ', '.join(['float'] * 9), 'twice', 'add(40, 2)', 1, b'', ':8:3: unsupported syntax: the native function add takes 9 floats, and a native function takes at most 8'),
]
# NIF.callback of a function that is no callback is refused where it stands.
NO_CALLBACK = '''defmodule Calls do
  use NIF, linux: "./none.so", macos: "./none.so", windows: "./none.dll"

  def plain(x), do: x

  def main do
    IO.inspect(NIF.callback(&plain/1))
  end
end
'''
# What NIF.load gives: Elixir's {:error, {reason, text}} for a library that
# does not load, and :ok for one that does.
LOADED = '''defmodule Loaded do
  def main do
    IO.inspect(NIF.load("./absent"))
    case :erlang.load_nif(~c"./absent", 0) do
      :ok -> IO.puts("loaded")
      {:error, {reason, _}} -> IO.puts("not loaded: " <> Atom.to_string(reason))
    end
    IO.inspect(NIF.load("./small"))
  end
end
'''


def compiled(cc, source, output, *more):
    done = subprocess.run([cc, '-shared', '-fPIC', '-O1', f'-I{HEADER}', *more, '-o', str(output), str(source), '-lm'], capture_output=True, timeout=300)
    assert done.returncode == 0, (str(source), done.stderr.decode(errors='replace')[-2000:])


def elixir_prints(cc, work):
    """What Elixir prints for conform.exs with the library built for the
    BEAM, None where there is no Elixir with its erl_nif.h, and what an
    Elixir that did not run it said."""
    elixir, erl = shutil.which('elixir'), shutil.which('erl')
    if not elixir or not erl:
        return None
    root = subprocess.run([erl, '-noshell', '-eval', 'io:format("~s", [code:root_dir()]), halt().'], capture_output=True, timeout=120).stdout.decode()
    headers = sorted(Path(root).glob('erts-*/include/erl_nif.h'))
    if not headers:
        return None
    beam = work / 'beam'
    beam.mkdir()
    # (On macOS a library's symbols of the BEAM's are bound when it is loaded.)
    late = ['-undefined', 'dynamic_lookup'] if sys.platform == 'darwin' else []
    compiled(cc, TESTS / 'conform.c', beam / 'conform.so', '-DALCHEM_NIF_BEAM', f'-I{headers[-1].parent}', *late)
    shutil.copy(TESTS / 'conform.exs', beam / 'conform.exs')
    ran = subprocess.run([elixir, 'conform.exs'], cwd=beam, capture_output=True, timeout=300)
    # An Elixir that does not run the script (one older than its syntax, or
    # one that cannot start) is not asked: what it says is printed.
    return ran.stdout if ran.returncode == 0 else ran.stderr.decode(errors='replace').strip()[-300:] or f'status {ran.returncode}'


def held(alchem, cc, base, loader):
    """alchem, a program of this machine, with the libraries cc builds: what
    conform.exs prints is Elixir's, the libraries that are not there or not
    as declared fail, and a built program asks for the loader only when it
    loads a library. Whether Elixir was asked here: None, or what it said."""
    expected = (TESTS / 'conform.stdout').read_bytes()
    work = base / 'conform'
    work.mkdir()
    compiled(cc, TESTS / 'conform.c', work / 'conform.so')
    shutil.copy(TESTS / 'conform.exs', work / 'conform.exs')
    ran = subprocess.run([str(alchem), 'conform.exs'], cwd=work, capture_output=True, timeout=300)
    assert (ran.stdout, ran.returncode) == (expected, 0), ('conform.exs', ran.stdout.decode(errors='replace'), ran.returncode, ran.stderr.decode(errors='replace')[-2000:])
    asked = elixir_prints(cc, base)
    assert not isinstance(asked, bytes) or asked == expected, ('Elixir prints otherwise than tests/native/conform.stdout', asked.decode(errors='replace'))
    # A thread of the library's own wakes the program through a signal
    # (tests/native/ticker.c), the other processes running meanwhile.
    ticks = base / 'ticker'
    ticks.mkdir()
    compiled(cc, TESTS / 'ticker.c', ticks / 'ticker.so', '-pthread')
    shutil.copy(TESTS / 'ticker.exs', ticks / 'ticker.exs')
    ran = subprocess.run([str(alchem), 'ticker.exs'], cwd=ticks, capture_output=True, timeout=300)
    assert (ran.stdout, ran.returncode) == (b'another process ran meanwhile\n{42925, 50}\n', 0), ('ticker.exs', ran.stdout, ran.returncode, ran.stderr.decode(errors='replace')[-1000:])
    # Plain C, called as a system's library is (use NIF, @native):
    # tests/native/direct.c, every C type, arguments past the registers.
    direct = base / 'direct'
    direct.mkdir()
    compiled(cc, TESTS / 'direct.c', direct / 'direct.so')
    shutil.copy(TESTS / 'direct.exs', direct / 'direct.exs')
    ran = subprocess.run([str(alchem), 'direct.exs'], cwd=direct, capture_output=True, timeout=300)
    assert (ran.stdout, ran.returncode) == ((TESTS / 'direct.stdout').read_bytes(), 0), ('direct.exs', ran.stdout.decode(errors='replace'), ran.returncode, ran.stderr.decode(errors='replace')[-1000:])
    # C that calls the program back, on its thread and another's
    # Dirty calls (tests/native/dirty.c): each on a thread of its own while
    # the program's other processes go on.
    if callbacks_here():
        dirty = base / 'dirty'
        dirty.mkdir()
        compiled(cc, TESTS / 'dirty.c', dirty / 'dirty.so', '-pthread')
        shutil.copy(TESTS / 'dirty.exs', dirty / 'dirty.exs')
        ran = subprocess.run([str(alchem), 'dirty.exs'], cwd=dirty, capture_output=True, timeout=300)
        assert (ran.stdout, ran.returncode) == ((TESTS / 'dirty.stdout').read_bytes(), 0), ('dirty.exs', ran.stdout.decode(errors='replace'), ran.returncode, ran.stderr.decode(errors='replace')[-1000:])
        # alchem fmt keeps each @native and @dirty above its @spec, and the
        # program formatted gives the same; @dirty is refused where it
        # cannot be: on a function of an alchem_nif.h library, a callback.
        shutil.copy(TESTS / 'dirty.exs', dirty / 'dirty.alc')
        made = subprocess.run([str(alchem), 'fmt', 'dirty.alc'], cwd=dirty, capture_output=True, timeout=300)
        ran = subprocess.run([str(alchem), 'run', 'dirty.alc'], cwd=dirty, capture_output=True, timeout=300)
        assert made.returncode == 0 and (ran.stdout, ran.returncode) == ((TESTS / 'dirty.stdout').read_bytes(), 0), ('dirty.alc formatted', made.stderr, ran.stdout, ran.stderr.decode(errors='replace')[-1000:])
        # A program's end ends its process at once, with its status, whatever
        # thread still runs (tests/native/ending.exs).
        shutil.copy(TESTS / 'ending.exs', dirty / 'ending.alc')
        built = subprocess.run([str(alchem), 'build', '-o', 'ending', 'ending.alc'], cwd=dirty, capture_output=True, timeout=300)
        assert built.returncode == 0, ('ending.alc', built.stderr.decode(errors='replace')[-1000:])
        late = endings(dirty / 'ending', dirty)
        assert not late, late
        for name, text, place in (('nifdirty.alc', ADDER.replace('  @spec add(', '  @dirty true\n  @spec add(', 1), 'nifdirty.alc:9:3: '), ('calldirty.alc', CALLBACK_DIRTY, 'calldirty.alc:5:3: ')):
            (dirty / name).write_text(text)
            ran = subprocess.run([str(alchem), 'check', name], cwd=dirty, capture_output=True, timeout=300)
            assert ran.returncode != 0 and place + 'unsupported syntax: @dirty is for a function of a system\'s library' in ran.stdout.decode(errors='replace') + ran.stderr.decode(errors='replace'), (name, ran.returncode, ran.stdout, ran.stderr)
    # (tests/native/callbacks.c).
    if callbacks_here():
        calls = base / 'callbacks'
        calls.mkdir()
        compiled(cc, TESTS / 'callbacks.c', calls / 'callbacks.so', '-pthread')
        shutil.copy(TESTS / 'callbacks.exs', calls / 'callbacks.exs')
        ran = subprocess.run([str(alchem), 'callbacks.exs'], cwd=calls, capture_output=True, timeout=300)
        assert (ran.stdout, ran.returncode) == ((TESTS / 'callbacks.stdout').read_bytes(), 0), ('callbacks.exs', ran.stdout.decode(errors='replace'), ran.returncode, ran.stderr.decode(errors='replace')[-1000:])
        # The callback example of spec/alchem-native.md as it is written:
        # NIF.callback from a module of another file (#367), and alchem fmt
        # keeps the @spec of each native function (#366).
        spec = base / 'spec'
        spec.mkdir()
        for name, text in spec_programs().items():
            (spec / name).write_text(text)
        ran = subprocess.run([str(alchem), 'run', 'main.alc'], cwd=spec, capture_output=True, timeout=300)
        assert (ran.stdout, ran.returncode) == (b'<<1, 0, 0, 0, 2, 0, 0, 0, 3, 0, 0, 0>>\n', 0), ('the spec\'s callback example', ran.stdout, ran.returncode, ran.stderr.decode(errors='replace')[-1000:])
        (spec / 'adder.alc').write_text(ADDER)
        made = subprocess.run([str(alchem), 'fmt', 'libc.alc', 'adder.alc'], cwd=spec, capture_output=True, timeout=300)
        assert made.returncode == 0 and (spec / 'libc.alc').read_text() == FORMATTED_LIBC and (spec / 'adder.alc').read_text() == FORMATTED_ADDER, (made.stdout, made.stderr, (spec / 'libc.alc').read_text(), (spec / 'adder.alc').read_text())
        again = subprocess.run([str(alchem), 'fmt', '--check', '.'], cwd=spec, capture_output=True, timeout=300)
        ran = subprocess.run([str(alchem), 'run', 'main.alc'], cwd=spec, capture_output=True, timeout=300)
        assert again.returncode == 0 and (ran.stdout, ran.returncode) == (b'<<1, 0, 0, 0, 2, 0, 0, 0, 3, 0, 0, 0>>\n', 0), (again.stdout, again.stderr, ran.stdout, ran.stderr.decode(errors='replace')[-1000:])
        # A native function of no arguments, written def name, do:, in a
        # file of two modules, named as main's entry starts (#365).
        (spec / 'two.alc').write_text(TWO_MODULES)
        ran = subprocess.run([str(alchem), 'run', 'two.alc'], cwd=spec, capture_output=True, timeout=300)
        assert (ran.stdout, ran.returncode) == (b'true\n', 0), ('two.alc', ran.stdout, ran.returncode, ran.stderr.decode(errors='replace')[-1000:])
    small = base / 'small'
    small.mkdir()
    (small / 'small.c').write_text(SMALL)
    compiled(cc, small / 'small.c', small / 'small.so')
    for number, (library, types, other, call, status, printed, said) in enumerate(FAILING):
        script = small / f'case{number}.exs'
        script.write_text(HEAD % (library, types, other, other, call))
        ran = subprocess.run([str(alchem), script.name], cwd=small, capture_output=True, timeout=300)
        assert (ran.stdout, ran.returncode) == (printed, status) and said in ran.stderr.decode(errors='replace'), (number, ran.stdout, ran.returncode, ran.stderr.decode(errors='replace')[-1000:])
    (small / 'loaded.alc').write_text(LOADED)
    ran = subprocess.run([str(alchem), 'run', 'loaded.alc'], cwd=small, capture_output=True, timeout=300)
    # (inspect breaks a long value over lines, as Elixir's does.)
    said = ' '.join(ran.stdout.decode(errors='replace').split()) + '\n'
    assert ran.returncode == 0 and said.startswith('{:error, {:load_failed, "Failed to load NIF library ./absent: ') and said.endswith(' not loaded: load_failed :ok\n'), (said, ran.stderr.decode(errors='replace')[-1000:])
    (small / 'nocallback.alc').write_text(NO_CALLBACK)
    ran = subprocess.run([str(alchem), 'run', 'nocallback.alc'], cwd=small, capture_output=True, timeout=300)
    assert ran.returncode == 1 and 'nocallback.alc:7:16: unsupported syntax: NIF.callback(&Calls.plain/1): Calls.plain/1 is no callback' in ran.stderr.decode(errors='replace'), (ran.returncode, ran.stderr.decode(errors='replace')[-1000:])
    # A program built is a dynamically linked one that runs on its own,
    # and one without a native function is static as before.
    (small / 'built.alc').write_text(BUILT)
    (small / 'plain.alc').write_text(PLAIN)
    for name, dynamic, printed in (('built', True, b'42\n'), ('plain', False, b'plain\n')):
        built = subprocess.run([str(alchem), 'build', '-o', name, name + '.alc'], cwd=small, capture_output=True, timeout=300)
        assert built.returncode == 0, (name, built.stderr.decode(errors='replace')[-1000:])
        assert loader is None or (loader in (small / name).read_bytes()) == dynamic, name
        ran = subprocess.run([str(small / name)], cwd=small, capture_output=True, timeout=300)
        assert (ran.stdout, ran.returncode) == (printed, 0), (name, ran.stdout, ran.returncode, ran.stderr.decode(errors='replace')[-1000:])
    return expected.count(10), asked


def endings(program, work, limit=20):
    """What is wrong of the rows of tests/native/ending.ways, each a kind of
    thread, a way of ending and the status Elixir ends with: program, given
    the kind and the way, starts a thread that goes on for a minute, prints
    the way and ends so. Every row is started at once and all must have
    ended, with their status, within limit seconds: a third of what the
    thread has left, and a hundred times what a program takes to end, so a
    loaded machine does not fail it and a process that waits for its thread
    does. One that has not ended is killed."""
    rows = [row.split() for row in (TESTS / 'ending.ways').read_text().splitlines() if row.strip()]
    started = [(kind, way, int(status), subprocess.Popen([str(program), kind, way], cwd=work, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE)) for kind, way, status in rows]
    until = time.monotonic() + limit
    wrong = []
    for kind, way, status, child in started:
        try:
            out, err = child.communicate(timeout=max(0.1, until - time.monotonic()))
        except subprocess.TimeoutExpired:
            child.kill()
            out, err = child.communicate()
            wrong.append(f'{kind} {way}: still running after {limit} s (it printed {out!r})')
            continue
        if (out.replace(b'\r\n', b'\n'), child.returncode) != (way.encode() + b'\n', status):
            wrong.append(f'{kind} {way}: printed {out!r} and ended with status {child.returncode}, not {status}: {err.decode(errors="replace")[-300:]}')
    return wrong


# A callback marked dirty, which is refused (spec/alchem-native.md, "Dirty
# calls").
CALLBACK_DIRTY = '''defmodule LibC do
  use NIF, linux: "libc.so.6", macos: "/usr/lib/libSystem.B.dylib", windows: "msvcrt.dll"

  @dirty true
  @spec compare(NIF.pointer(), NIF.pointer()) :: NIF.i32()
  def compare(a, b) do
    a - b
  end
end

defmodule Main do
  def main() do
    IO.inspect(NIF.callback(&LibC.compare/2))
  end
end
'''


def spec_programs():
    """The files of spec/alchem-native.md's callback example: each block
    that starts with a comment naming its file."""
    text = (ROOT / 'spec/alchem-native.md').read_text()
    found = dict(re.findall(r'```elixir\n# ([a-z_]+\.alc)\n(.*?)```', text, re.S))
    assert set(found) == {'libc.alc', 'main.alc'}, sorted(found)
    return found


ADDER = """defmodule Adder do
  @on_load :load

  def load do
    NIF.load("./adder")
  end

  @spec add(integer, integer) :: integer
  def add(_a, _b), do: NIF.error(:nif_not_loaded)
end
"""

FORMATTED_ADDER = """defmodule Adder do
  @on_load :load

  def load do
    NIF.load("./adder")
  end

  @spec add(integer, integer) :: integer
  def add(_a, _b), do: NIF.error(:nif_not_loaded)
end
"""

FORMATTED_LIBC = """defmodule LibC do
  use NIF, linux: "libc.so.6", macos: "/usr/lib/libSystem.B.dylib", windows: "msvcrt.dll"

  @spec qsort(NIF.buffer(), NIF.u64(), NIF.u64(), NIF.pointer()) :: :ok
  def qsort(_base, _count, _size, _compare), do: NIF.error(:nif_not_loaded)

  @spec compare(NIF.pointer(), NIF.pointer()) :: NIF.i32()
  def compare(a, b) do
    <<x::little-signed-32>> = NIF.bytes(a, 4)
    <<y::little-signed-32>> = NIF.bytes(b, 4)

    cond do
      x < y -> -1
      x > y -> 1
      true -> 0
    end
  end
end
"""

TWO_MODULES = """defmodule Probe do
  use NIF, linux: "libc.so.6", macos: "/usr/lib/libSystem.B.dylib", windows: "msvcrt.dll"

  @native "getpid"
  @spec main_pid() :: NIF.i32()
  def main_pid, do: NIF.error(:nif_not_loaded)
end

defmodule Main do
  def main() do
    IO.inspect(Probe.main_pid() > 0)
  end
end
"""


def callbacks_here():
    """Whether callbacks are made on this machine's system yet: Linux and
    macOS (Windows' job of CI runs them itself)."""
    return sys.platform.startswith('linux') or sys.platform == 'darwin'


def passed(name, where, lines, asked):
    print(f'PASS {name}: {where}the {lines} lines of tests/native/conform.exs are what Elixir prints with the same library built for the BEAM{"" if asked is None else " (asked here too)" if isinstance(asked, bytes) else " (the Elixir here did not run it: " + asked + ")"}; {len(FAILING) - 2} libraries that are not there or not as declared fail with the reason, a type a native function does not take is refused where its @spec is, a library\'s own thread wakes the program through a signal, plain C is called as a system\'s library{", dirty on threads of its own, and calls the program back" if callbacks_here() else ""}, and NIF.load gives Elixir\'s {{:error, {{:load_failed, text}}}}; a program without one is static')


def builder():
    spec = spec_from_file_location('build_alchem', ROOT / 'scripts/build-alchem.py')
    module = module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def c_compiler():
    cc = shutil.which('cc') or shutil.which('gcc') or shutil.which('clang')
    assert cc, 'no C compiler (cc, gcc or clang) to build the library of native functions with'
    return cc


def verify(compiler, alchem=None):
    """With the compiler of Linux x86-64, or on macOS with the compiler built
    for it (scripts/verify-darwin.py), where every program is one dyld links
    and none is static. alchem, where given, is the alchem that compiler
    built (the one whose library counts, harness/library_coverage.py): it is
    not built again."""
    build = builder()
    platform = build.platform_of(compiler)
    assert platform in ('linux/amd64', 'darwin/arm64'), f'the compiler of this gate makes Linux x86-64 or macOS programs, not {platform}'
    with tempfile.TemporaryDirectory(prefix='alchem-native-functions-') as top:
        base = Path(top)
        if alchem is None:
            alchem = base / 'alchem'
            build.build(compiler, alchem, platform == 'darwin/arm64')
        lines, asked = held(alchem, c_compiler(), base, None if platform == 'darwin/arm64' else b'/lib64/ld-linux-x86-64.so.2\0')
    passed('native_functions', 'on macOS ' if platform == 'darwin/arm64' else '', lines, asked)


if __name__ == '__main__':
    verify(Path(sys.argv[1]).resolve())
