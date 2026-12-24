#!/usr/bin/env python3
"""How much work alchem does, counted and not timed.

    steps.py COMPILER COMMAND FILE...       the steps of `alchem COMMAND FILE`

A step is a function begun: of the commands (tools/*.alc) and of the
library (library/*.alc, but Sys). A loop in Alchem is a function that calls
itself, so what is done ten times over is ten times the steps, on whatever
machine and beside whatever else it runs. The processor's seconds of the
same work are not so: a thousand ifs took 15 times the seconds of a hundred
on one machine and 23 on a runner whose other gates took from its caches,
with the same compiler, and the count is 9.8 times on both.

The count of one run and the next of the same file differ by less than a
part in ten thousand (5,177,972 to 5,178,437 over six checks of a hundred
ifs): what waits is asked again as the clock goes. A step is no measure of
what one function costs, only of how many were begun: work that grows
within a single call of the compiler's own (a text joined to a longer one,
memory collected) is not counted. harness/check_scaling.py's growth keeps
the clock and the memory for that.

A copy of native/ is made, as harness/library_coverage.py makes its own, in
which every function begins by calling Sys.stepped; Sys.stepped, which only
that copy holds, adds one to a word of the file ALCHEM_STEPS names, mapped
on its first call (and does nothing where it names none). What a command
calls of the library is the library of the compiler that built it, so the
compiler alone is made of the copy first and alchem is built by that one.
The tables written out as data (tools/*-data.alc) hold no function that
works and are left as they are.

The file is opened and mapped with Linux x86-64's system calls, as the
gates run (scripts/verify-quick.py).
"""
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
import re
import shutil
import struct
import subprocess
import sys

import library_coverage

ROOT = Path(__file__).resolve().parents[1]

# Sys.stepped: on its first call the file is opened, made eight bytes long and
# mapped, shared, so that what is counted is in the file whenever the
# program ends and however; Sys.state() + 152 holds where (-1 where
# ALCHEM_STEPS names no file, -2 while it is opened, so that what that
# calls counts nothing).
STEPPED = '''#: stepped/0 needs state/0
  def stepped(): integer do
    s = Sys.state()
    m = Sys.peek(s + 152)
    if m > 0 do
      Sys.poke(m, Sys.peek(m) + 1)
      0
    else
      if m == 0 do
        Sys.poke(s + 152, -2)
        p = System.get_env("ALCHEM_STEPS", "")
        if p == "" do Sys.poke(s + 152, -1) else
          fd = Sys.call(2, Sys.addr(p <> "\\x00"), 66, 420)
          Sys.call(77, fd, 8, 0)
          Sys.poke(s + 152, Sys.call(9, 0, 4096, 3, 1, fd, 0))
        end
      end
      0
    end
  end
'''
DEF = re.compile(r'\s*defp? ')
# What the build writes anew by its text (scripts/build-alchem.py) is left as
# it stands: a main, and a function of no parameters written on one line,
# which says a word (system(), the guide's version) and does no work.
KEPT = re.compile(r'\s*def main\(\)|\s*defp? [a-z_0-9?!]+\(\).* end$')


def stepped(line):
    """A def line with the call of Sys.stepped at the start of its body."""
    if line.endswith(' do'):
        return [line, '    Sys.stepped()']
    if line.endswith(' end') and ' do ' in line:
        head, _, body = line.partition(' do ')
        return [head + ' do', '    Sys.stepped()', '    ' + body[:-len(' end')], '  end']
    raise ValueError(f'a def the copy cannot count: {line}')


def stepping(text, library):
    """A file whose functions call Sys.stepped; a library file names it among
    what each function needs."""
    out, lines, within = [], text.split('\n'), not library
    for at, line in enumerate(lines):
        head = library_coverage.HEAD.fullmatch(line) if library else None
        if head:
            within = True
            out.append(line + (' Sys.stepped/0' if head[5] else ' needs Sys.stepped/0'))
        elif library and line.startswith('#: struct'):
            within = False
            out.append(line)
        elif within and DEF.match(line) and not library_coverage.handle(lines, at) and not (not library and KEPT.match(line)):
            out.extend(stepped(line))
        else:
            out.append(line)
    return '\n'.join(out)


def copy(base):
    """native/ in base with every function counted, its prelude regenerated."""
    tree = base / 'native'
    shutil.copytree(ROOT, tree, ignore=shutil.ignore_patterns('build', '.cache', 'tests', '__pycache__'))
    for path in sorted((tree / 'library').glob('*.alc')):
        path.write_text(path.read_text().rstrip('\n') + '\n' + STEPPED if path.stem == 'Sys' else stepping(path.read_text(), True))
    for path in sorted((tree / 'tools').glob('*.alc')):
        if not path.stem.endswith('-data'):
            path.write_text(stepping(path.read_text(), False))
    made = subprocess.run([sys.executable, str(tree / 'scripts/generate-prelude.py')], capture_output=True, text=True, timeout=600)
    assert made.returncode == 0, made.stdout + made.stderr
    return tree


def counting(compiler, base):
    """alchem built from a copy of native/ in base whose functions count:
    the compiler alone of the copy first, which builds it."""
    tree = copy(Path(base))
    alone, alchem = Path(base) / 'compiler-stepping', Path(base) / 'alchem-stepping'
    library_coverage.bare(tree, Path(compiler).resolve(), alone)
    spec = spec_from_file_location('stepping_build_alchem', tree / 'scripts/build-alchem.py')
    builder = module_from_spec(spec)
    spec.loader.exec_module(builder)
    builder.build(alone, alchem, False)
    return alchem


def read(file):
    """The steps a run left in its file; 0 where it left none."""
    file = Path(file)
    return struct.unpack('<q', file.read_bytes()[:8])[0] if file.exists() and file.stat().st_size >= 8 else 0


def counted(alchem, arguments, cwd, file, **env):
    """(status, standard output and error, the steps) of alchem run so."""
    Path(file).unlink(missing_ok=True)
    done = subprocess.run([str(alchem), *arguments], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, cwd=cwd, env={'PATH': '', 'HOME': str(cwd), **env, 'ALCHEM_STEPS': str(file)})
    return done.returncode, done.stdout, read(file)


def examples():
    """The copy counts what it should."""
    # A function of several lines, and one written on a line.
    assert stepped('  def f(x: integer): integer do') == ['  def f(x: integer): integer do', '    Sys.stepped()']
    assert stepped('  defp g(x) do x + 1 end') == ['  defp g(x) do', '    Sys.stepped()', '    x + 1', '  end']
    try:
        stepped('  def h(x),')
        raise AssertionError('a def of another form was taken')
    except ValueError:
        pass
    # A tool: every function but its main and a word the build writes anew.
    tool = 'defmodule T do\n  def system(): string do "linux" end\n  def f(x) do\n    x\n  end\n  def main() do\n    f(1)\n  end\nend'
    assert stepping(tool, False) == 'defmodule T do\n  def system(): string do "linux" end\n  def f(x) do\n    Sys.stepped()\n    x\n  end\n  def main() do\n    f(1)\n  end\nend'
    # The library: each function needs Sys.stepped and calls it; what stands
    # before the first of them, and a struct's fields, are left.
    library = '# T\n#: f/1 needs g/1\n  def f(x) do\n    g(x)\n  end\n#: g/1\n  def g(x) do x end\n#: struct T\n  x: integer'
    assert stepping(library, True) == ('# T\n#: f/1 needs g/1 Sys.stepped/0\n  def f(x) do\n    Sys.stepped()\n    g(x)\n  end\n'
                                      '#: g/1 needs Sys.stepped/0\n  def g(x) do\n    Sys.stepped()\n    x\n  end\n#: struct T\n  x: integer')
    # Every function of the tools and the library is of those two forms.
    for folder in ('tools', 'library'):
        for path in sorted((ROOT / folder).glob('*.alc')):
            if path.stem != 'Sys' and not path.stem.endswith('-data'):
                stepping(path.read_text(), folder == 'library')


if __name__ == '__main__':
    import tempfile
    examples()
    with tempfile.TemporaryDirectory(prefix='alchem-steps-') as top:
        alchem = counting(sys.argv[1], top)
        for name in sys.argv[3:]:
            status, said, steps = counted(alchem, [sys.argv[2], str(Path(name).resolve())], top, Path(top) / 'steps')
            print(f'{steps}\t{status}\t{name}' + ('\n' + said.decode('utf8', 'replace') if said else ''))
