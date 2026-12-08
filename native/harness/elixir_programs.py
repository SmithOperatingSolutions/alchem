#!/usr/bin/env python3
"""The programs of tests/elixir print what Elixir prints for them.

Each is written twice, NAME.alc as Alchem writes it and NAME.exs as Elixir
does, and NAME.stdout (with NAME.status when it is not 0) is what Elixir
printed, given NAME.stdin on standard input where there is one, recorded
by scripts/generate-elixir-programs.py, which needs
Elixir; this gate does not. alchem run NAME.alc must print the same on
standard output and end with the same status, and so must alchem NAME.exs,
the program as Elixir writes it, but for those of WRITTEN, which still need
what their entry there says. The modules a program
imports (Alchem's files hold one module each) are in the directory NAME,
copied beside it. What the language gains is
tested here, against Elixir: the Go compiler, whose reference is frozen,
is not asked.
"""
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import threads
from concurrent.futures import ThreadPoolExecutor

ROOT = Path(__file__).resolve().parents[1]
PROGRAMS = ROOT / 'tests/elixir'

# The programs whose .exs, as Elixir writes it, alchem does not run yet, and
# what each needs.
WRITTEN = {
    'assertions_in_programs': 'import ExUnit.Assertions and ExUnit.CaptureIO in a module; assert_raise with an exception module; assert_receive and refute_receive on the mailbox of self()',
    'bindings': 'import ExUnit.Assertions in a module',
    'bindings_stop': 'import ExUnit.Assertions in a module',
    'clauses': 'import ExUnit.Assertions in a module',
    'closures': 'a closure returned by an untyped function; a guard on an anonymous function clause',
    'collections': 'tuple_size; an untyped function that returns {}',
    'control_flow': 'import in a module; a guard in a for generator; raise as the end of an untyped function; a guard in a with clause',
    'core_library': 'MapSet.new() bound without a type, its element type learned from a later put',
    'function_values': 'an anonymous function applied where it is written, its types inferred ((fn x -> x * 2 end).(21))',
    'json_values': '@derive JSON.Encoder',
    'list_sharing': 'import in a module; an untyped function given only as a capture (&push/2)',
    'map_sharing': 'import in a module; an untyped function given only as a capture (&record/2)',
    'map_traversal': "an untyped empty map with string keys; Enum.at's result used as a tuple or a function",
    'operations': 'an untyped function given only as a capture (&explode/1, &collect/2)',
    'parity_more': 'a custom sigil\'s modifiers as a charlist (~c"r")',
    'parity_next': 'a function head with defaults and no body (def total(list, start \\\\ 0))',
    'protocols': 'a protocol function of arity 2',
    'ranges_keys': 'File.stream!(path, [:append]) as what Stream.into writes into',
    'stream': 'Stream.transform and Stream.resource functions that give {:halt, acc} or {[x], acc}',
    'strings_more': 'Map.get_and_update with a function that gives :pop; an untyped empty map with string keys',
    'strings_time': 'import ExUnit.Assertions in a module',
    'system_more': 'IO.ANSI.format\'s chardata form ([:red, "hi"])',
    'tagged_unions': '@spec; an untyped function whose clauses take tuples of different sizes',
    'values': 'an untyped function whose case takes lists of several element types',
}


def verify(compiler):
    programs = sorted(PROGRAMS.glob('*.alc'))
    assert programs, 'tests/elixir holds no program'
    spec = spec_from_file_location('build_alchem', ROOT / 'scripts/build-alchem.py')
    builder = module_from_spec(spec)
    spec.loader.exec_module(builder)
    with tempfile.TemporaryDirectory(prefix='alchem-elixir-programs-') as top:
        base = Path(top)
        alchem = base / 'alchem'
        builder.build(compiler, alchem, builder.platform_of(compiler).startswith('darwin/'))
        # Each program in a directory of its own, side by side
        # (harness/threads.py), checked in the order of their names.
        def one(program):
            assert program.with_suffix('.exs').exists() and program.with_suffix('.stdout').exists(), f'{program.name}: no {program.stem}.exs or {program.stem}.stdout; run scripts/generate-elixir-programs.py'
            work = base / program.stem
            work.mkdir()
            shutil.copy(program, work / program.name)
            if (PROGRAMS / program.stem).is_dir():
                shutil.copytree(PROGRAMS / program.stem, work / program.stem)
            given = program.with_suffix('.stdin').read_bytes() if program.with_suffix('.stdin').exists() else b''
            done = subprocess.run([str(alchem), 'run', program.name], cwd=work, capture_output=True, timeout=300, input=given)
            status = int(program.with_suffix('.status').read_text()) if program.with_suffix('.status').exists() else 0
            expected = program.with_suffix('.stdout').read_bytes()
            assert (done.stdout, done.returncode) == (expected, status), (program.name, done.stdout.decode(errors='replace'), done.returncode, done.stderr.decode(errors='replace')[-2000:], expected.decode(errors='replace'), status)
            script = program.with_suffix('.exs')
            shutil.copy(script, work / script.name)
            ran = subprocess.run([str(alchem), script.name], cwd=work, capture_output=True, timeout=300, input=given)
            same = (ran.stdout, ran.returncode) == (expected, status)
            if program.stem in WRITTEN:
                assert not same, f'{script.name} runs as Elixir writes it now: take it out of WRITTEN'
            else:
                assert same, (script.name, ran.stdout.decode(errors='replace'), ran.returncode, ran.stderr.decode(errors='replace')[-2000:], expected.decode(errors='replace'), status)
        with ThreadPoolExecutor(threads.count()) as pool:
            threads.ordered(pool, [(lambda program=program: one(program)) for program in programs])
    assert set(WRITTEN) <= {p.stem for p in programs}, sorted(set(WRITTEN) - {p.stem for p in programs})
    print(f'PASS elixir_programs: {len(programs)} programs of tests/elixir print what Elixir prints for them, and end as it does; {len(programs) - len(WRITTEN)} as Elixir writes them')


if __name__ == '__main__':
    verify(Path(sys.argv[1]).resolve())
