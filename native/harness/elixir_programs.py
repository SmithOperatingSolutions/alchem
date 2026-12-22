#!/usr/bin/env python3
"""The programs of tests/elixir print what Elixir prints for them.

Each is written twice, NAME.alc as Alchem writes it and NAME.exs as Elixir
does, and NAME.stdout (with NAME.status when it is not 0) is what Elixir
printed, given NAME.stdin on standard input where there is one, recorded
by scripts/generate-elixir-programs.py, which needs
Elixir; the check does not. They are run once, in the gate suites
(harness/fixtures.py), with the alchem that counts the library's functions
(harness/library_coverage.py), and in the nightly and requested runs with
alchem as it is released too; this file is that check (compared), and run
on its own the check with alchem as it is released. alchem run NAME.alc
must print the same on
standard output and end with the same status, and so must alchem NAME.exs,
the program as Elixir writes it, but for those of WRITTEN, which still need
what their entry there says.

Most of the programs are written once: NAME.exs is NAME.alc, byte for
byte, followed by the one call of its main (twin). alchem reads such a
script as the module it holds, so the two runs compiled one text twice,
and the second was a third of the gate's time. Such a program is run as
Elixir writes it, NAME.exs, which is every line of NAME.alc and the call;
the nightly and requested runs (ALCHEM_EVERY_GATE) run NAME.alc as well,
as every run does for a program whose two texts differ. The modules a program
imports (Alchem's files hold one module each) are in the directory NAME,
copied beside it. What the language gains is
tested here, against Elixir: the Go compiler, whose reference is frozen,
is not asked.
"""
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
import difflib
import os
import re
import shlex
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
    'closures': 'a function bound to a name whose only call passes a value bound later by a case pattern (flag_of = fn flag -> flag end, called flag_of.(flag) inside case {3, true} do {captured, flag} -> ...), so nothing gives its parameter a type where it is bound',
    'core_library': 'MapSet.new() bound without a type, its element type learned from a later put',
    'file_writes': 'a function bound to a name whose parameter is a function, called with an fn literal (run = fn g -> g.("f") end), so nothing gives its parameter a type where it is made',
    'reduce_typed_start': 'an untyped function given to Enum.reduce as &record/2 from %{} or [], whose body reads its accumulator (Map.get(counts, n, 0), map_size(counts), Enum.count(items)), so nothing gives its parameters a type',
    'ranges_keys': 'File.stream!(path, [:append]) as what Stream.into writes into',
    'stream': 'Stream.transform and Stream.resource functions that give {:halt, acc} or {[x], acc}',
    'values': 'two parameters of an untyped function compared with ==, given values of different types (same(1, nil))',
}

# The programs Elixir does not compile, and why: alchem must refuse them, at
# a place in them. Any other recording of a failure that printed nothing is
# a program that was never run, which every refusal of alchem's would match
# (collection_elixir_values was one, for the 170 values it compares).
REFUSED = {
    'undefined_calls': 'a call of a function that no module has, in a function that is not called',
}


def unrun(answers):
    """The programs of answers, name to (output, status), that ended before
    they printed anything and are not of REFUSED."""
    return sorted(name for name, (stdout, status) in answers.items() if status and not stdout and name not in REFUSED)


# What follows NAME.alc's text in the NAME.exs of a program written once:
# the one call of its main.
CALLED = re.compile(r'\n*[A-Z][A-Za-z0-9_.]*\.main\(\)\n*')


def twin(program):
    """Whether NAME.exs is NAME.alc followed by the one call of its main,
    and runs as Elixir writes it (not of WRITTEN): one text, which alchem
    reads as the same module either way."""
    written = program.read_text().rstrip('\n')
    script = program.with_suffix('.exs').read_text()
    return program.stem not in WRITTEN and script.startswith(written) and CALLED.fullmatch(script[len(written):]) is not None


def both():
    """Whether a program written once is run as Alchem writes it too: in
    the nightly and requested runs, which run every gate."""
    return os.environ.get('ALCHEM_EVERY_GATE') == '1'


def compared(alchem, base, env=None, only=None, twice=None):
    """Every program of tests/elixir (or those named in only) run with
    alchem in a directory of its own under base, side by side
    (harness/threads.py), env the environment (None: this one's): what
    failed, in the order of the programs' names, as (what, what it printed
    and its status, what Elixir printed and its). A program written once
    (twin) is run as Elixir writes it alone, unless twice (None: both())."""
    twice = both() if twice is None else twice
    programs = sorted(PROGRAMS.glob('*.alc'))
    assert programs, 'tests/elixir holds no program'
    assert set(WRITTEN) <= {p.stem for p in programs}, sorted(set(WRITTEN) - {p.stem for p in programs})
    programs = [p for p in programs if only is None or p.stem in only]
    never = unrun({p.stem: (p.with_suffix('.stdout').read_bytes(), int(p.with_suffix('.status').read_text())) for p in programs if p.with_suffix('.status').exists()})
    assert not never, f'{", ".join(never)}: Elixir did not run the program recorded; run it with elixir and see why'
    work_top = Path(base) / 'elixir-programs'

    def one(program):
        assert program.with_suffix('.exs').exists() and program.with_suffix('.stdout').exists(), f'{program.name}: no {program.stem}.exs or {program.stem}.stdout; run scripts/generate-elixir-programs.py'
        work = work_top / program.stem
        work.mkdir(parents=True)
        shutil.copy(program, work / program.name)
        if (PROGRAMS / program.stem).is_dir():
            shutil.copytree(PROGRAMS / program.stem, work / program.stem)
        given = program.with_suffix('.stdin').read_bytes() if program.with_suffix('.stdin').exists() else b''
        status = int(program.with_suffix('.status').read_text()) if program.with_suffix('.status').exists() else 0
        expected = program.with_suffix('.stdout').read_bytes()
        failed = []
        # Each run has a directory of its own as System.tmp_dir!, as a
        # program that writes there (path_wildcard) and its twin, or its
        # formatted copy, run side by side would meet in one.
        alone = dict(env if env is not None else os.environ, TMPDIR=str(work))
        if twice or not twin(program):
            done = subprocess.run([str(alchem), 'run', program.name], cwd=work, capture_output=True, timeout=300, input=given, env=alone)
            if (done.stdout, done.returncode) != (expected, status):
                failed.append((program.name, done.stdout.decode(errors='replace'), done.returncode, done.stderr.decode(errors='replace')[-2000:], expected.decode(errors='replace'), status))
        script = program.with_suffix('.exs')
        shutil.copy(script, work / script.name)
        alone_script = work / 'script-tmp'
        alone_script.mkdir()
        ran = subprocess.run([str(alchem), script.name], cwd=work, capture_output=True, timeout=300, input=given, env=dict(alone, TMPDIR=str(alone_script)))
        same = (ran.stdout, ran.returncode) == (expected, status)
        if program.stem in WRITTEN and same:
            failed.append((script.name, f'runs as Elixir writes it now: take {program.stem} out of WRITTEN'))
        elif program.stem in REFUSED and (b'E_COMPILE' in ran.stderr or not re.search(rb'\.exs:\d+:\d+: ', ran.stderr)):
            failed.append((script.name, 'is not refused at a place in it', ran.stderr.decode(errors='replace')[-2000:]))
        elif program.stem not in WRITTEN and not same:
            failed.append((script.name, ran.stdout.decode(errors='replace'), ran.returncode, ran.stderr.decode(errors='replace')[-2000:], expected.decode(errors='replace'), status))
        return failed

    with ThreadPoolExecutor(threads.count()) as pool:
        return [f for found in threads.ordered(pool, [(lambda program=program: one(program)) for program in programs]) for f in found]


def said():
    """What a run in which none failed shows."""
    programs = sorted(PROGRAMS.glob('*.alc'))
    once = 0 if both() else sum(1 for p in programs if twin(p))
    return f'{len(programs)} programs of tests/elixir print what Elixir prints for them, and end as it does; {len(programs) - len(WRITTEN)} as Elixir writes them' + (f', {once} of them one text for both, run so' if once else '')


def examples():
    """What fails, tried with a stand-in alchem: a program and its script
    that print what Elixir printed pass; one that prints other fails, as
    does its script; a script of WRITTEN that prints what Elixir printed
    fails, to be taken out of WRITTEN; a program written once is run
    as Elixir writes it, and as Alchem writes it too where both are asked;
    and a recording of a program that never ran is found (unrun)."""
    programs = sorted(PROGRAMS.glob('*.alc'))
    plain = next(p.stem for p in programs if p.stem not in WRITTEN and not twin(p))
    once = next(p.stem for p in programs if twin(p))
    written = sorted(WRITTEN)[0]
    assert not any(twin(PROGRAMS / f'{stem}.alc') for stem in WRITTEN)
    assert unrun({'a': (b'', 1), 'b': (b'x', 1), 'c': (b'', 0), sorted(REFUSED)[0]: (b'', 1)}) == ['a']
    assert CALLED.fullmatch('\n\nMain.main()\n') and CALLED.fullmatch('\nA.B.main()') and not CALLED.fullmatch('\nMain.main()\nMain.main()\n') and not CALLED.fullmatch('\nIO.puts(1)\nMain.main()\n') and not CALLED.fullmatch('')

    def answer(stem):
        status = int((PROGRAMS / f'{stem}.status').read_text()) if (PROGRAMS / f'{stem}.status').exists() else 0
        return f'{stem}) cat {shlex.quote(str(PROGRAMS / f"{stem}.stdout"))}; exit {status};;'

    with tempfile.TemporaryDirectory(prefix='alchem-elixir-programs-examples-') as top:
        fake = Path(top) / 'alchem'
        fake.write_text(f'#!/bin/sh\ncase "$(basename "$PWD")" in {answer(plain)} {answer(once)} {answer(written)} esac\necho other\n')
        fake.chmod(0o755)
        failed = [f[0] for f in compared(fake, Path(top) / 'right', only={plain, once, written}, twice=False)]
        assert failed == [f'{written}.exs'], failed
        fake.write_text('#!/bin/sh\necho other\n')
        failed = [f[0] for f in compared(fake, Path(top) / 'wrong', only={plain, once, written}, twice=False)]
        assert sorted(failed) == sorted([f'{plain}.alc', f'{plain}.exs', f'{once}.exs', f'{written}.alc']), failed
        failed = [f[0] for f in compared(fake, Path(top) / 'wrong-both', only={plain, once, written}, twice=True)]
        assert sorted(failed) == sorted([f'{plain}.alc', f'{plain}.exs', f'{once}.alc', f'{once}.exs', f'{written}.alc']), failed


def parted(failure):
    """A failure of compared with the first lines the program printed
    otherwise, not all of them: a job's log keeps its end alone."""
    if len(failure) != 6:
        return failure
    name, printed, status, errors, expected, wanted = failure
    lines = list(difflib.ndiff(expected.split('\n'), printed.split('\n')))
    return (name, [line[:300] for line in lines if line[:2] in ('- ', '+ ')][:20], status, errors[-500:], wanted)


def verify(compiler):
    """The gate, as it was before the suites ran these programs (they now
    run in the gate suites, harness/fixtures.py, with the alchem that counts
    the library's functions): with alchem built from compiler."""
    examples()
    spec = spec_from_file_location('build_alchem', ROOT / 'scripts/build-alchem.py')
    builder = module_from_spec(spec)
    spec.loader.exec_module(builder)
    with tempfile.TemporaryDirectory(prefix='alchem-elixir-programs-') as top:
        base = Path(top)
        alchem = base / 'alchem'
        builder.build(compiler, alchem, builder.platform_of(compiler).startswith('darwin/'))
        failed = compared(alchem, base)
    assert not failed, [parted(f) for f in failed]
    print('PASS elixir_programs: ' + said())


if __name__ == '__main__':
    verify(Path(sys.argv[1]).resolve())
