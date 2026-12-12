#!/usr/bin/env python3
"""The order of values: every program gives what Elixir gives.

harness/ordering-cases.json.xz holds the programs (scripts/generate-ordering-cases.py
makes them) and for each one answer and where it is from
(scripts/record-held-cases.py ordering records them; Elixir is not run
here). They sort, take the least and the greatest and compare, with every
ordered library function and option, values of every type with an order
(integers, floats, strings, booleans, atoms, and tuples and lists of them,
nested), lists, maps and ranges, empty and with duplicates, and values the
compiler gives no order.

- a program that is an Elixir program, as it is written or once its types
  are taken away, is held to the status Elixir ends with and what it prints;
- one that is not (List.keysort/1, the sorters :up and :down, a sum type,
  a text Elixir refuses) is held to what the compiler gave when it was
  recorded, or to being refused, with why. OWN is the most there may be of
  them.

What a program writes on standard error is the compiler's own, and is held
to what it was when recorded.

A program that is Elixir's and that the compiler answers otherwise, or
refuses, is listed in harness/ordering-differences.tsv with its cause, one
of CAUSES, and held to what the compiler gives now; the list only gets
shorter (record-held-cases.py ordering --probe, and LISTED with it).

RUNS and REJECTS are written here, with the shapes around the wrong result
this gate was written against; a program of RUNS that fails ends with
status 1, as Elixir's scripts do, where the reference's ended with 2
(elixir_forms.ended)."""
from elixir_forms import charlists, options, ended
# Windows' run of these programs (scripts/windows-examples.py) takes their
# output as Elixir writes it, as this gate does.
AS_ELIXIR = charlists
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]

# The wrong result this gate was written against, and the shapes around it.
RUNS=[('defmodule M do\n'
  '  def main() do\n'
  'IO.inspect(Enum.sort([{1, {2, 3}}, {1, {1, 3}}]))\n'
  'IO.inspect(Enum.sort([[[2], [1]], [[1, 5]], [[1], []]]))\n'
  'IO.inspect(Enum.max([{1, 2, 3, 4, 5, 6, 7}, {1, 2, 3, 4, 5, 6, 8}]))\n'
  'IO.inspect(List.keysort([{[2, 1], :a}, {[2], :b}, {[], :c}]))\n'
  'IO.inspect(max({1.5, "a", [true]}, {1.5, "a", [false, true]}))\n'
  'IO.inspect(Enum.sort_by(["bb", "a", "ccc"], fn s -> {String.length(s) > 1, s} end, :desc))\n'
  '  end\n'
  'end\n',
  0,
  b'[{1, {1, 3}}, {1, {2, 3}}]\n[[[1], []], [[1, 5]], [[2], [1]]]\n{1, 2, 3, 4, 5, 6, 8}\n[{[], :c}, {[2], :b}, {[2, 1], :a}]\n{1.5, "a", [true]}\n["ccc", "bb", "a"]\n',
  b''),
 ('defmodule M do\n'
  '  def main() do\n'
  'e: list[tuple[integer, string]] = []\n'
  'IO.inspect(Enum.sort(e))\n'
  'IO.inspect([1] |> Enum.drop(1)\n'
  '  |> Enum.max())\n'
  '  end\n'
  'end\n',
  2,
  b'[]\n',
  b'<stdin>:6:6: empty error\n  at M.main (<stdin>:5)\n')]
REJECTS=['defmodule M do\n  def main() do\nIO.inspect(Enum.sort([some(1), none]))\n  end\nend\n',
 'defmodule M do\n  def main() do\nIO.inspect({1, 2} < {1, 3})\n  end\nend\n',
 'defmodule M do\n  def less(x: t, y: t): boolean do\n    x < y\n  end\n  def main() do\nIO.inspect(less(1, 2))\n  end\nend\n']


# The most programs that may be listed as differing from Elixir, and the
# most that may be held to the compiler's own answer.
LISTED = 326
OWN = 527
# Why a listed program differs (as harness/written.py tells them).
CAUSES = {
    'float-overflow': ('wrong', 'float arithmetic past the greatest float gives +Inf, and Inf - Inf NaN, which then sort and print; Elixir raises ArithmeticError: Enum.reduce([1.0e308, 10.0], 1.0, fn a, b -> a * b end) is +Inf'),
    'sort-calls': ('wrong', 'a sorter that prints is asked of other pairs, in another order, than Elixir\'s merge sort asks it; the sorted result is the same'),
    'list-of-enumerable': ('wrong', 'List.delete(1..3, 2) and List.foldl(MapSet.new([1, 2]), 0, f) take a range or a set; Elixir\'s List functions take lists and raise'),
    'rescue-message': ('wrong', 'a rescued name is the failure\'s message, so "rescued " <> x of an Enum.max([]) prints; Elixir\'s x is the Enum.EmptyError and <> raises'),
    'term-order': ('refused', 'values the compiler gives no order (maps, sets, ranges, regexes, tuples of maps, an integer beside a string or a float) are refused where they are sorted or compared; Elixir orders every term'),
    'fallback-type': ('refused', 'Enum.max(%{3 => 1, 1 => 2}, fn -> 0 end), whose fallback is of another type than the elements, is refused; Elixir gives the greatest'),
    'range-in-list': ('refused', 'List.flatten([1..3]) is refused; Elixir gives [1..3]'),
    'compiler-alone': ('documented', 'the gate gives the compiler the program alone: an inspected value too long for a line is written on one, and Enum.sort([]), Enum.sort(%{}) and sorts of streams of tuples are refused, where alchem, whose front end types them first, gives what Elixir gives'),
}


def load(name, path):
    spec = spec_from_file_location(name, path)
    module = module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def verify(compiler):
    with tempfile.TemporaryDirectory(prefix='alchem-ordering-') as d:
        out=Path(d)/'out'
        for source,status,stdout,stderr in RUNS:
            result=subprocess.run([str(compiler)],input=source.encode(),capture_output=True,env={'PATH':''},timeout=60)
            assert (result.returncode,result.stderr)==(0,b''),(source,result.returncode,result.stderr)
            out.unlink(missing_ok=True);out.write_bytes(result.stdout);out.chmod(0o700)
            run=subprocess.run([str(out)],capture_output=True,env={'PATH':''},timeout=60)
            assert (run.returncode,run.stdout,run.stderr)==(ended(status),charlists(options(stdout)),charlists(options(stderr))),(source,run,status,stdout,stderr)
        for source in REJECTS:
            result=subprocess.run([str(compiler)],input=source.encode(),capture_output=True,env={'PATH':''},timeout=60)
            assert (result.returncode,result.stdout)==(65,b''),(source,result.returncode)
    recorder=load('record_held_cases',ROOT/'scripts/record-held-cases.py')
    recorder.examples()
    print(f'PASS ordering: {len(RUNS)} programs written here run as they should, {len(REJECTS)} rejected; '+recorder.verify('ordering',compiler,LISTED,OWN,CAUSES)+'; sort, max, min, min_max, the _by forms, keysort, List.sort and min/max over every type with an order')


if __name__=='__main__':verify(Path(sys.argv[1]).resolve())
