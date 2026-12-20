#!/usr/bin/env python3
"""Writes tests/fixtures/bigint_values_test.alc: BigInt's arithmetic, held to
what Elixir's integers give; and tests/elixir/bigint_random.alc and .exs, the
table's random pairs as a program of the operators, whose answer
scripts/generate-elixir-programs.py records from Elixir.

    scripts/generate-bigint-tests.py             write the module from the table
    scripts/generate-bigint-tests.py --check     fail where the module on disk is
                                                 not what would be written; with
                                                 --elixir, where the table is not
                                                 what Elixir gives either
    scripts/generate-bigint-tests.py --record    ask Elixir again and write the
                                                 table, then the module

scripts/bigint-tests.tsv is the table: the operands, chosen here, and beside
them what Elixir 1.20.5 printed for each operation on them. Nothing in it is
written by hand. A row is

    pair   a  b  a+b  a-b  a*b  div(a,b)  rem(a,b)  compare
    one    a  -a  abs(a)  bits
    pow    a  n  a**n
    shift  a  n  a<<<n  a>>>n
    text   text  String.to_integer(text)  Integer.parse(text)

where an operation Elixir raises for is the exception's name, a colon and its
message, and Integer.parse's result is the number, a bar and the rest, or
error. The operands are the numbers around the limbs' ends (2**30, 2**60,
2**90), around the 64 bits where a value changes between small and big
(2**63 either way), numbers of several limbs, and a slice of random pairs of
a fixed seed.
"""
from pathlib import Path
import random
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
TABLE = ROOT / 'scripts/bigint-tests.tsv'
MODULE = ROOT / 'tests/fixtures/bigint_values_test.alc'
PROGRAM = ROOT / 'tests/elixir/bigint_random.alc'

EDGES = [
    0, 1, -1, 2**30 - 1, 2**30, -(2**30), 2**31 + 5, 2**60 - 1, -(2**60), 2**62,
    2**63 - 1, 2**63, -(2**63), -(2**63) - 1, 2**64 - 1, -(2**64), 2**90 - 1, 2**90,
    -(2**120) - 1, 10**18, -(10**27), 3**80, -(7**50), 2**300 - 1,
]


def operands():
    """The rows' operands, before Elixir is asked: (kind, a, b) each."""
    rows = [('pair', a, b) for a in EDGES for b in EDGES]
    r = random.Random(578)

    def some(bits):
        v = r.getrandbits(r.randint(1, bits))
        return -v if r.random() < 0.4 else v
    # Pairs of any size up to 400 bits, then of limbs that are all ones or
    # all zeros (carries and borrows that run), then a longer over a
    # shorter and a number over its own product (divisions that come out).
    for _ in range(60):
        rows.append(('pair', some(400), some(400)))
    for _ in range(20):
        def limbs():
            v = 0
            for _ in range(r.randint(2, 7)):
                v = (v << 30) | r.choice([0, 2**30 - 1, 1, 2**29, r.getrandbits(30)])
            return -v if r.random() < 0.4 else v
        rows.append(('pair', limbs(), limbs()))
    for _ in range(20):
        a, b = some(900), some(300) or 7
        rows.append(('pair', a * b + r.choice([0, 0, 1, -1, b // 2]), b))
    rows += [('one', a, 0) for a in EDGES]
    for a in [0, 1, -1, 2, -2, 3, -3, 10, 2**30, -(2**31) - 1, 2**63, 10**20 + 7]:
        for n in [0, 1, 2, 3, 5, 16, 63, 64, 65, -1]:
            rows.append(('pow', a, n))
    for a in [0, 1, -1, 5, -5, 2**30 - 1, 2**62, -(2**63), 2**63, -(2**64) - 1, 2**100 + 12345, -(2**100) - 12345, 3**70]:
        for n in [0, 1, 29, 30, 31, 59, 60, 61, 62, 63, 64, 65, 90, 150, -1, -30, -70]:
            rows.append(('shift', a, n))
    texts = ['0', '-0', '+0', '7', '-7', '+7', '007', '-007', '+007', '9223372036854775807', '9223372036854775808',
             '-9223372036854775808', '-9223372036854775809', '18446744073709551616', '0000000000000000000018446744073709551616',
             '123456789012345678901234567890', '-123456789012345678901234567890', '+123456789012345678901234567890',
             '1000000000', '999999999', '1000000000000000000', '100000000000000000000000000000000000000000000000000',
             '', '-', '+', '--1', '+-1', '1_000', '1 000', ' 1', '1 ', '12x', 'x12', '1.5', '1e3', '0x10', '१२३',
             '12345678901234567890abc', '-12345678901234567890 rest', '+5+5', '99999999999999999999999999\n']
    rows += [('text', t, 0) for t in texts]
    return rows


SCRIPT = r'''
import Bitwise
said = fn f ->
  try do
    f.()
  rescue
    e -> inspect(e.__struct__) <> ": " <> Exception.message(e)
  end
end
int = fn f -> said.(fn -> Integer.to_string(f.()) end) end
rows = Code.eval_file("rows.exs") |> elem(0)
for row <- rows do
  line = case row do
    {:pair, a, b} ->
      order = cond do a < b -> "lt"; a == b -> "eq"; true -> "gt" end
      ["pair", "#{a}", "#{b}", "#{a + b}", "#{a - b}", "#{a * b}", int.(fn -> div(a, b) end), int.(fn -> rem(a, b) end), order]
    {:one, a} ->
      bits = if a == 0, do: 0, else: byte_size(Integer.to_string(abs(a), 2))
      ["one", "#{a}", "#{-a}", "#{abs(a)}", "#{bits}"]
    {:pow, a, n} -> ["pow", "#{a}", "#{n}", int.(fn -> Integer.pow(a, n) end)]
    {:shift, a, n} -> ["shift", "#{a}", "#{n}", "#{a <<< n}", "#{a >>> n}"]
    {:text, t} ->
      parsed = case Integer.parse(t) do
        {n, rest} -> "#{n}|#{rest}"
        :error -> "error"
      end
      ["text", t, int.(fn -> String.to_integer(t) end), parsed]
  end
  IO.puts(Enum.map_join(line, "\t", fn field -> field |> String.replace("\\", "\\\\") |> String.replace("\n", "\\n") end))
end
'''


def elixir_says():
    """The table as Elixir gives it for the operands."""
    elixir = shutil.which('elixir')
    if not elixir:
        raise SystemExit('elixir is not on the path')

    def term(row):
        kind, a, b = row
        if kind == 'text':
            return '{:text, <<' + ', '.join(str(byte) for byte in a.encode()) + '>>}'
        if kind == 'one':
            return f'{{:one, {a}}}'
        return f'{{:{kind}, {a}, {b}}}'
    with tempfile.TemporaryDirectory(prefix='alchem-bigint-tests-') as d:
        (Path(d) / 'rows.exs').write_text('[' + ',\n'.join(term(row) for row in operands()) + ']\n')
        (Path(d) / 'ask.exs').write_text(SCRIPT)
        done = subprocess.run([elixir, 'ask.exs'], cwd=d, capture_output=True, text=True, timeout=600)
        if done.returncode != 0:
            raise SystemExit(done.stdout + done.stderr)
        return done.stdout


def literal(text):
    """A field of the table as a string of Alchem."""
    return '"' + text.replace('"', '\\"').replace('#{', '\\#{') + '"'


def module(table):
    rows = [line.split('\t') for line in table.split('\n') if line]
    by = {}
    for row in rows:
        by.setdefault(row[0], []).append(row[1:])

    def listed(kind):
        return ',\n'.join('      {' + ', '.join(literal(field) for field in row) + '}' for row in by[kind])
    strings = lambda n: 'tuple[' + ', '.join(['string'] * n) + ']'
    return f'''defmodule BigintValuesTest do
  @moduletag area: "BigInt"
  # Written by scripts/generate-bigint-tests.py from scripts/bigint-tests.tsv:
  # every answer here is what Elixir 1.20.5 printed for the same operation
  # on its own integers. A change is made there, not here.

  def big(text: string): BigInt do
    BigInt.from_string(text)
  end

  # What a function gives, as its digits, or the exception it raises with
  # its message, as the table has it.
  def said(f: fn[BigInt]): string do
    try do
      BigInt.to_string(f.())
    rescue
      e in ArithmeticError -> "ArithmeticError: " <> Exception.message(e)
      e in ArgumentError -> "ArgumentError: " <> Exception.message(e)
      e in SystemLimitError -> "SystemLimitError: " <> Exception.message(e)
    end
  end

  def parsed(text: string): string do
    case BigInt.parse(text) do
      {{n, rest}} -> BigInt.to_string(n) <> "|" <> rest
      :error -> "error"
    end
  end

  # a, b, a + b, a - b, a * b, div(a, b), rem(a, b) and how a compares with b.
  def pairs(): list[{strings(8)}] do
    [
{listed('pair')}
    ]
  end

  # a, -a, abs(a) and the bits of its size.
  def ones(): list[{strings(4)}] do
    [
{listed('one')}
    ]
  end

  # a, n and a ** n.
  def powers(): list[{strings(3)}] do
    [
{listed('pow')}
    ]
  end

  # a, n, a <<< n and a >>> n.
  def shifts(): list[{strings(4)}] do
    [
{listed('shift')}
    ]
  end

  # A text, String.to_integer of it and Integer.parse of it.
  def texts(): list[{strings(3)}] do
    [
{listed('text')}
    ]
  end

  describe "two values" do
    test "added" do
      Enum.each(pairs(), fn {{a, b, sum, _, _, _, _, _}} ->
        assert {{a, b, BigInt.to_string(BigInt.add(big(a), big(b)))}} == {{a, b, sum}}
      end)
    end

    test "subtracted" do
      Enum.each(pairs(), fn {{a, b, _, difference, _, _, _, _}} ->
        assert {{a, b, BigInt.to_string(BigInt.subtract(big(a), big(b)))}} == {{a, b, difference}}
      end)
    end

    test "multiplied" do
      Enum.each(pairs(), fn {{a, b, _, _, product, _, _, _}} ->
        assert {{a, b, BigInt.to_string(BigInt.multiply(big(a), big(b)))}} == {{a, b, product}}
      end)
    end

    test "compared, and the same only where they are the same number" do
      Enum.each(pairs(), fn {{a, b, _, _, _, _, _, order}} ->
        x = big(a)
        y = big(b)
        assert {{a, b, Atom.to_string(BigInt.compare(x, y))}} == {{a, b, order}}
        assert {{a, b, x == y}} == {{a, b, order == "eq"}}
        assert {{a, b, BigInt.lt(x, y), BigInt.le(x, y)}} == {{a, b, order == "lt", order != "gt"}}
        assert {{a, b, BigInt.gt(x, y), BigInt.ge(x, y)}} == {{a, b, order == "gt", order != "lt"}}
        assert {{a, b, BigInt.max(x, y), BigInt.min(x, y)}} == {{a, b, if order == "lt" do y else x end, if order == "lt" do x else y end}}
      end)
    end
  end

  describe "one value" do
    test "negated, its size, and how many bits that takes" do
      Enum.each(ones(), fn {{a, negated, size, bits}} ->
        assert {{a, BigInt.to_string(BigInt.negate(big(a)))}} == {{a, negated}}
        assert {{a, BigInt.to_string(BigInt.abs(big(a)))}} == {{a, size}}
        assert {{a, Integer.to_string(BigInt.bit_length(big(a)))}} == {{a, bits}}
      end)
    end

    test "written as the digits it was read from" do
      Enum.each(ones(), fn {{a, _, _, _}} -> assert BigInt.to_string(big(a)) == a end)
    end
  end
end
'''


def module_steps(table):
    """The module with what the second step of the type adds: division,
    powers, shifts and texts."""
    text = module(table)
    more = '''
  describe "two values divided" do
    test "div, toward zero, and by zero Elixir's ArithmeticError" do
      Enum.each(pairs(), fn {a, b, _, _, _, quotient, _, _} ->
        assert {a, b, said(fn -> BigInt.div(big(a), big(b)) end)} == {a, b, quotient}
      end)
    end

    test "rem, with the sign of the first" do
      Enum.each(pairs(), fn {a, b, _, _, _, _, left, _} ->
        assert {a, b, said(fn -> BigInt.rem(big(a), big(b)) end)} == {a, b, left}
      end)
    end
  end

  describe "a value and an integer" do
    test "a power, and below zero Elixir's ArithmeticError" do
      Enum.each(powers(), fn {a, n, power} ->
        assert {a, n, said(fn -> BigInt.pow(big(a), String.to_integer(n)) end)} == {a, n, power}
      end)
    end

    test "shifted to the left and to the right, a count below zero the other way" do
      Enum.each(shifts(), fn {a, n, left, right} ->
        assert {a, n, BigInt.to_string(BigInt.shift_left(big(a), String.to_integer(n)))} == {a, n, left}
        assert {a, n, BigInt.to_string(BigInt.shift_right(big(a), String.to_integer(n)))} == {a, n, right}
      end)
    end
  end

  describe "a text" do
    test "read whole, as String.to_integer reads it" do
      Enum.each(texts(), fn {text, whole, _} ->
        assert {text, said(fn -> BigInt.from_string(text) end)} == {text, whole}
      end)
    end

    test "read from its start, as Integer.parse reads it" do
      Enum.each(texts(), fn {text, _, start} -> assert {text, parsed(text)} == {text, start} end)
    end
  end
end
'''
    assert text.endswith('end\n')
    return text[:-len('end\n')] + more


def program(table):
    """tests/elixir/bigint_random: the table's random pairs, written as
    literals and taken through the operators themselves, by Elixir and by
    alchem alike."""
    rows = [line.split('\t') for line in table.split('\n') if line.startswith('pair\t')][len(EDGES) ** 2:]
    listed = ',\n'.join(f'      {{{row[1]}, {row[2]}}}' for row in rows)
    return f'''defmodule Main do
  # Random pairs of a fixed seed (scripts/generate-bigint-tests.py, which
  # writes this file), each an integer literal of any size where a
  # BigInt.t() is expected, through every operator.

  @spec pairs() :: [{{BigInt.t(), BigInt.t()}}]
  def pairs() do
    [
{listed}
    ]
  end

  @spec said(BigInt.t(), BigInt.t()) :: :ok
  def said(a, b) do
    IO.puts("#{{a}} and #{{b}}: #{{a + b}} #{{a - b}} #{{a * b}} #{{-a}} #{{abs(b)}} #{{max(a, b)}} #{{min(a, b)}}")
    IO.puts("  #{{a < b}} #{{a <= b}} #{{a == b}} #{{a != b}} #{{a >= b}} #{{a > b}} #{{a ** 2 - b ** 3}}")

    if b == 0 do
      IO.puts("  by zero")
    else
      IO.puts("  #{{div(a, b)}} #{{rem(a, b)}} #{{div(a, b) * b + rem(a, b) == a}}")
    end

    :ok
  end

  def main() do
    Enum.each(pairs(), fn {{a, b}} -> said(a, b) end)
  end
end
'''


def main():
    args = sys.argv[1:]
    if '--record' in args:
        TABLE.write_text(elixir_says())
    table = TABLE.read_text()
    made = module_steps(table)
    pair = program(table)
    twins = {PROGRAM: pair, PROGRAM.with_suffix('.exs'): pair + '\nMain.main()\n'}
    if '--check' in args:
        for path, text in [(MODULE, made)] + list(twins.items()):
            if not path.exists() or path.read_text() != text:
                raise SystemExit(f'{path.relative_to(ROOT)} is not what scripts/generate-bigint-tests.py writes from its table')
        if '--elixir' in args and elixir_says() != table:
            raise SystemExit(f'{TABLE.relative_to(ROOT)} is not what Elixir gives: run scripts/generate-bigint-tests.py --record')
        print(f'checked {len(table.splitlines())} rows of BigInt against {"Elixir and " if "--elixir" in args else ""}the module')
        return
    MODULE.write_text(made)
    for path, text in twins.items():
        path.write_text(text)
    print(f'wrote {MODULE.relative_to(ROOT)}: {len(table.splitlines())} rows')


if __name__ == '__main__':
    main()
