#!/usr/bin/env python3
"""alchem check and alchem fmt take a large file in time and memory that
grow as the file does (spec/source-capacity.md, "The alchem command").

A module of 4,000 functions, each function calling the one before it, a
note above every third and an @doc on every fifth, written as the
formatter writes it:

- `alchem fmt --check` finds nothing to change, so every function, note and
  @doc is where it was written: the parser gathers them last first and
  turns them round;
- `alchem check` takes it, and `alchem run` prints its sum.

And the checker's own processes are over when it has done with them: a
list written within lists within lists, each tried in turn, is checked in
64 GiB of address space. (Every try starts a process to keep its notes,
whose stack is a gigabyte of address space until the process is over; they
were only asked to stop and never ran, 91,000 of them for the program
below, and one more try of the list was the 131,000 a program's address
space holds: the check ended with status 71 and said nothing.)

growth (the gate check_growth, harness/check_growth.py, which runs where
the front end or the compiler changed and in the nightly and requested
runs) takes the module of 4,000 functions and one of 32,000: eight times
the functions take less than twenty-four times the processor's time (lists
were searched and copied for every function, in the parser, the checker's
passes and the formatter: twice the functions took four times as long, so
eight times would take sixty-four), and 32,000 take less than 4 GiB (2
now; the arena was used up before).

The time is what the processor spent on the command, not the clock's: the
gates run side by side, and a clock would measure the others too.
"""
import os
import resource
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]


def module(count):
    parts = ['defmodule Many do\n']
    for i in range(count):
        if i:
            parts.append('\n')
        if i % 3 == 0:
            parts.append(f'  # The sum up to {i}.\n')
        if i % 5 == 0:
            parts.append(f'  @doc """\n  Adds {i}.\n  """\n')
        parts.append(f'  def f{i}(n: integer): integer do\n    {f"f{i - 1}(n) + {i}" if i else "n"}\n  end\n')
    parts.append(f'\n  def main() do\n    IO.puts(Integer.to_string(f{count - 1}(1)))\n  end\nend\n')
    return ''.join(parts)


NESTED = (
    'defmodule Nested do\n'
    '  def main() do\n'
    '    IO.puts(inspect(Enum.max(Enum.max([[[5], [100], [255]], [[1], [1, 1], [100, -1, 2]], [[9223372036854775807, 42], [1, 42], [0, 10, 0]]]))))\n'
    '  end\n'
    'end\n')


def measured(compiler, counts, nested=False):
    """alchem built by the compiler, over the module of each count: fmt
    --check finds nothing and check takes it; with nested, the nested lists
    are checked first and the first module is run. For each count, (the
    processor's seconds of its check, the most memory in bytes)."""
    spec = spec_from_file_location('build_alchem', ROOT / 'scripts/build-alchem.py')
    builder = module_from_spec(spec)
    spec.loader.exec_module(builder)
    with tempfile.TemporaryDirectory(prefix='alchem-check-scaling-') as top:
        alchem = Path(top) / 'alchem'
        builder.build(compiler, alchem, builder.platform_of(compiler).startswith('darwin/'))

        def run(*arguments, space=None):
            """(status, standard output and error, the processor's seconds, the most memory in bytes)."""
            within = (lambda: resource.setrlimit(resource.RLIMIT_AS, (space, space))) if space else None
            child = subprocess.Popen([str(alchem), *arguments], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, cwd=top, env={'PATH': '', 'HOME': top}, preexec_fn=within)
            said = child.stdout.read()
            _, status, usage = os.wait4(child.pid, 0)
            return os.waitstatus_to_exitcode(status), said, usage.ru_utime, usage.ru_maxrss * (1 if sys.platform == 'darwin' else 1024)

        if nested:
            (Path(top) / 'nested.alc').write_text(NESTED)
            status, said, _, _ = run('check', 'nested.alc', space=64 << 30)
            assert (status, said) == (0, b''), ('check of nested lists in 64 GiB of address space', status, said[:200])
        taken = {}
        for count in counts:
            file = Path(top) / f'many{count}.alc'
            file.write_text(module(count))
            status, said, _, _ = run('fmt', '--check', file.name)
            assert (status, said) == (0, b''), (count, 'fmt --check', status, said[:200])
            status, said, seconds, memory = run('check', file.name)
            assert (status, said) == (0, b''), (count, 'check', status, said[:200])
            taken[count] = (seconds, memory)
        if nested:
            status, said, _, _ = run('run', f'many{counts[0]}.alc')
            assert (status, said) == (0, b'%d\n' % (1 + sum(range(counts[0])))), ('run', status, said[:200])
    return taken


def verify(compiler):
    (seconds, memory), = measured(compiler, [4000], nested=True).values()
    print(f'PASS check scaling: nested lists checked in 64 GiB of address space; alchem fmt, check and run of 4,000 functions with notes and @doc; check {seconds:.1f} s of the processor, {memory >> 20} MiB')


def growth(compiler):
    taken = measured(compiler, [4000, 32000])
    (small, _), (large, memory) = taken[4000], taken[32000]
    assert large < 24 * small + 2, f'32,000 functions took {large:.1f} s of the processor and 4,000 {small:.1f} s: more than twenty-four times'
    assert memory < 4 << 30, f'32,000 functions took {memory >> 20} MiB'
    print(f'PASS check growth: alchem fmt and check of 4,000 and 32,000 functions with notes and @doc; check {small:.1f} s and {large:.1f} s of the processor, {memory >> 20} MiB')


if __name__ == '__main__':
    verify(Path(sys.argv[1]).resolve())
