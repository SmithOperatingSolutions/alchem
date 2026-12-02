#!/usr/bin/env python3
"""The programs of tests/elixir print what Elixir prints for them.

Each is written twice, NAME.alc as Alchem writes it and NAME.exs as Elixir
does, and NAME.stdout (with NAME.status when it is not 0) is what Elixir
printed, recorded by scripts/generate-elixir-programs.py, which needs
Elixir; this gate does not. alchem run NAME.alc must print the same on
standard output and end with the same status. The modules a program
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

ROOT = Path(__file__).resolve().parents[1]
PROGRAMS = ROOT / 'tests/elixir'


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
        for program in programs:
            assert program.with_suffix('.exs').exists() and program.with_suffix('.stdout').exists(), f'{program.name}: no {program.stem}.exs or {program.stem}.stdout; run scripts/generate-elixir-programs.py'
            work = base / program.stem
            work.mkdir()
            shutil.copy(program, work / program.name)
            if (PROGRAMS / program.stem).is_dir():
                shutil.copytree(PROGRAMS / program.stem, work / program.stem)
            done = subprocess.run([str(alchem), 'run', program.name], cwd=work, capture_output=True, timeout=300)
            status = int(program.with_suffix('.status').read_text()) if program.with_suffix('.status').exists() else 0
            expected = program.with_suffix('.stdout').read_bytes()
            assert (done.stdout, done.returncode) == (expected, status), (program.name, done.stdout.decode(errors='replace'), done.returncode, done.stderr.decode(errors='replace')[-2000:], expected.decode(errors='replace'), status)
    print(f'PASS elixir_programs: {len(programs)} programs of tests/elixir print what Elixir prints for them, and end as it does')


if __name__ == '__main__':
    verify(Path(sys.argv[1]).resolve())
