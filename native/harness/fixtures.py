#!/usr/bin/env python3
"""The repository's own programs: the test files of tests/fixtures pass
under `alchem test` (the shared ones of the Go compiler's tests/fixtures
among them, which moved here: those that follow Elixir where the frozen
Go compiler does not assert Elixir's answers), the programs of
native/tests/programs give what the files beside them say, and
examples/kv is checked and its tests pass.
Every program of these and examples that imports
nothing is accepted by `alchem check`, but those the fixtures hold to be
refused. And a
reference to a builtin of one type (&String.reverse, Builtins of
compiler/syntax/builtins.go) needs neither its arity nor an expected type.
"""
from concurrent.futures import ThreadPoolExecutor
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
from elixir_forms import optioned

ROOT = Path(__file__).resolve().parents[1]
REPOSITORY = ROOT.parent
TESTS = 125
# A reference, a call of it, and what inspect writes of the result.
REFERENCES = [
    ('String.reverse', '"ab"', '"ba"'), ('Float.from_integer', '1', '1.0'), ('Float.to_string', '1.5', '"1.5"'),
    ('Float.floor', '1.5', '1.0'), ('Float.ceil', '1.5', '2.0'), ('Float.parse', '"1.5"', 'ok(1.5)'),
    ('File.exists', '"nope"', 'false'), ('System.env', '"ALCHEM_NOPE"', 'none'), ('String.starts_with', '"ab", "a"', 'true'),
    ('File.remove', '"nope"', 'error("remove nope: no such file or directory")'), ('File.list', '"nope"', 'error("open nope: no such file or directory")'),
    ('File.write', '"nope/x", "y"', 'error("open nope/x: no such file or directory")'), ('File.append', '"nope/x", "y"', 'error("open nope/x: no such file or directory")'),
    ('String.ends_with', '"ab", "b"', 'true'), ('String.replace', '"ab", "a", "c"', '"cb"')]


# A regex goes through generic functions, in a list, a map and a struct.
REGEXES = '''defmodule M do
  struct R do
    r: regex
  end

  def id(a: a): a do
    a
  end

  def main() do
    IO.inspect(Enum.any?([~r/a/, ~r/b/], fn r -> Regex.match?(r, "b") end))
    IO.inspect(Regex.source(List.first!([~r/x+/])))
    IO.inspect(Regex.match?(Map.fetch!(%{"k" => ~r/a/}, "k"), "cat"))
    IO.inspect(Regex.source(id(~r/y/)))
    IO.inspect(Regex.source(id(%R{r: ~r/z/}).r))
    IO.inspect(Enum.map([~r/a/, ~r/b/], &Regex.source/1))
  end
end
'''


# Written as alchem fmt writes it: a one-line @moduledoc, @typedoc and @doc
# stay strings and a heredoc stays a heredoc, as Elixir's formatter keeps
# them (#249), and ?a, ?\n, ?\s and -?\s keep their spelling (#240).
KEPT = '''defmodule Kept do
  @moduledoc "One line, kept as written."

  @typedoc "What a code is."
  @type code :: integer

  @doc "A line with \\"quotes\\", a \\\\ and \\#{braces}."
  def kind(?a) do
    "a"
  end

  def kind(c) when c == ?\\n do
    "newline"
  end

  def kind(_) do
    "other"
  end

  @doc """
  Two
  lines.
  """
  def main() do
    IO.inspect([?a, ?\\s, ?é, ??, ?\\\\, ?\\d, -?\\s])
  end
end
'''


# Functions as Elixir's formatter keeps them (mix format gives this file
# back unchanged): def f(x), do: value as written, past 98 columns with do:
# on the next line; functions written one after another without a blank
# line stay so where each is one line, and one of several lines has a
# blank line on each side; nothing added under @moduledoc or use.
KEPT_FUNCTIONS = '''defmodule LibC do
  use NIF, linux: "libc.so.6", macos: "/usr/lib/libSystem.B.dylib"

  @spec abs(NIF.i64()) :: NIF.i64()
  def abs(_n), do: NIF.error(:nif_not_loaded)
end

defmodule Doc do
  @moduledoc "One line."
  def a(), do: 1
end

defmodule Doc2 do
  @moduledoc """
  Two.
  """
  def b(), do: 2

  def c(x) do
    x
  end
end

defmodule Long do
  def a_function_with_a_long_name(first_argument, second_argument),
    do: first_argument + second_argument + 1

  def short(x), do: x
  def guarded(x) when x > 0, do: :pos
  def guarded(_), do: :other
end

defmodule Blocks do
  def a(x) do
    x
  end

  def b(), do: 1
  def c(), do: 2

  def d(y) do
    y
  end
end

defmodule A do
  @moduledoc "x"
  def c(x) do
    x
  end
end

defmodule B do
  use NIF, linux: "libc.so.6"
  def d(), do: 1
end

defmodule C do
  @moduledoc "y"
  @spec e() :: integer
  def e(), do: 1
end
'''


def verify(compiler):
    spec = spec_from_file_location('build_alchem', ROOT / 'scripts/build-alchem.py')
    builder = module_from_spec(spec)
    spec.loader.exec_module(builder)
    with tempfile.TemporaryDirectory(prefix='alchem-fixtures-') as top:
        base = Path(top).resolve()
        alchem = base / 'alchem'
        builder.build(compiler, alchem, builder.platform_of(compiler).startswith('darwin/'))
        env = {'PATH': '/usr/bin:/bin', 'HOME': str(base)}

        def check(path):
            done = subprocess.run([str(alchem), 'check', str(path)], capture_output=True, text=True, env=env, timeout=600)
            return path, done.returncode, done.stdout + done.stderr
        alone = [path for folder in ('examples', 'native/tests/fixtures', 'native/tests/programs') for path in sorted((REPOSITORY / folder).rglob('*.alc')) if 'import "' not in path.read_text()]
        assert len(alone) > 80, len(alone)
        with ThreadPoolExecutor(4) as pool:
            for path, status, said in pool.map(check, alone):
                assert status == 0, (str(path), said)
        work = base / 'references'
        work.mkdir()
        for name, arguments, shown in REFERENCES:
            body = [f'f = &{name}', f'IO.inspect(f({arguments}))', f'g = &{name}/{1 + arguments.count(", ")}', f'IO.inspect(g({arguments}))']
            (work / 'm.alc').write_text('defmodule M do\n  def main() do\n' + ''.join(f'    {line}\n' for line in body) + '  end\nend\n')
            done = subprocess.run([str(alchem), 'run', 'm.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
            assert (done.returncode, done.stdout, done.stderr) == (0, optioned(f'{shown}\n{shown}\n'), ''), (name, done)
        # A branch with a list that starts with none takes its type from the
        # other branch.
        held = ['a = if true do [none, some(1)] else [some(2)] end', 'b = case 1 do\n      1 -> [none]\n      _ -> [some(2)]\n    end',
                'c = cond do\n      true -> [none, some(1.5)]\n      true -> [some(1.0)]\n    end', 'd = try do\n      [none]\n    rescue\n      _ -> [some("x")]\n    end',
                'e = if false do [some(:a)] else [none] end', 'IO.inspect({a, b, c, d, e})']
        (work / 'm.alc').write_text('defmodule M do\n  def main() do\n' + ''.join(f'    {line}\n' for line in held) + '  end\nend\n')
        done = subprocess.run([str(alchem), 'run', 'm.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
        assert (done.returncode, done.stdout, done.stderr) == (0, '{[nil, 1], [nil], [nil, 1.5], [nil], [nil]}\n', ''), done
        (work / 'kept.alc').write_text(KEPT)
        done = subprocess.run([str(alchem), 'fmt', 'kept.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
        assert done.returncode == 0 and (work / 'kept.alc').read_text() == KEPT, (done, (work / 'kept.alc').read_text())
        (work / 'kept.alc').write_text(KEPT_FUNCTIONS)
        done = subprocess.run([str(alchem), 'fmt', 'kept.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
        assert done.returncode == 0 and (work / 'kept.alc').read_text() == KEPT_FUNCTIONS, (done, (work / 'kept.alc').read_text())
        (work / 'm.alc').write_text(REGEXES)
        done = subprocess.run([str(alchem), 'run', 'm.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
        assert (done.returncode, done.stdout, done.stderr) == (0, 'true\n"x+"\ntrue\n"y"\n"z"\n["a", "b"]\n', ''), done
        shutil.copytree(ROOT / 'tests/fixtures', base / 'fixtures')
        tests = subprocess.run([str(alchem), 'test', 'fixtures'], capture_output=True, text=True, cwd=base, env=env, timeout=1800)
        counted = re.search(r'^(\d+) tests, 0 failures$', tests.stdout, re.M)
        assert tests.returncode == 0 and counted and int(counted.group(1)) >= TESTS, (tests.returncode, tests.stdout[-3000:], tests.stderr[-1000:])
        # The key-value server example, which imports its modules: its
        # programs are accepted and its tests pass.
        shutil.copytree(REPOSITORY / 'examples/kv', base / 'kv')
        for program in ('main.alc', 'client.alc'):
            done = subprocess.run([str(alchem), 'check', program], capture_output=True, text=True, cwd=base / 'kv', env=env, timeout=600)
            assert done.returncode == 0, (program, done.stdout + done.stderr)
        kv = subprocess.run([str(alchem), 'test', 'test'], capture_output=True, text=True, cwd=base / 'kv', env=env, timeout=1800)
        assert kv.returncode == 0 and re.search(r'^\d+ tests, 0 failures$', kv.stdout, re.M), (kv.returncode, kv.stdout[-3000:], kv.stderr[-1000:])
        shutil.copytree(ROOT / 'tests/programs', base / 'programs')
        programs = subprocess.run([str(alchem), 'test', 'programs'], capture_output=True, text=True, cwd=base, env=env, timeout=1800)
        passed = programs.stdout.count('PASS ')
        assert programs.returncode == 0 and passed == len(list((ROOT / 'tests/programs').glob('*.alc'))), (programs.returncode, programs.stdout[-3000:], programs.stderr[-1000:])
    print(f'fixtures: {counted.group(1)} tests pass, {passed} programs give what they should, {len(alone)} programs are accepted, {len(REFERENCES)} builtins are referred to')


if __name__ == '__main__':
    import sys
    verify(Path(sys.argv[1]).resolve())
