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
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from elixir_forms import optioned
import elixir_programs
import formatted
import library_coverage
import threads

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


# A generator's guard (n when n != nil <- xs) and @derive, kept as written.
KEPT_GUARDS = '''defmodule KeptGuards do
  @moduledoc "One line, kept as written."
  @derive JSON.Encoder

  @typedoc "What a code is."
  @type code :: integer

  def main() do
    IO.inspect(for(n when n != nil <- [1, nil], do: n))

    for {k, v} when v > 1 <- [a: 1, b: 2] do
      IO.inspect(k)
    end
  end
end
'''

# Functions as Elixir's formatter keeps them (mix format gives this file
# back unchanged): def f(x), do: value as written, past 98 columns with do:
# on the next line; functions written one after another without a blank
# line stay so where each is one line, and one of several lines has a
# blank line on each side; nothing added under @moduledoc or use.
# What mix format gives back as it is: aliases (one, several, as:), a def
# without brackets, blank lines around a body's statements of several lines,
# an fn of clauses of two parameters, f.(x), x = case on the line after,
# and :erlang.nif_error as written.
KEPT_FORMS = '''defmodule Shop.Item do
  alias Shop.Item
  alias Tui.{Canvas, Widgets}
  alias Tui.Widgets.Label, as: L

  def load do
    :ok
  end

  def pick(x) do
    y = x + 1

    cond do
      y > 2 -> :big
      true -> :small
    end
  end

  def run() do
    f = fn
      {:a, n}, acc -> acc + n
      {:b, n}, acc when acc > 0 -> acc - n
      _, acc -> acc
    end

    g = fn a -> a end
    f.(g.({:a, 1}), 2)
  end

  def bound(x) do
    w =
      case x do
        1 -> :one
        _ -> :other
      end

    {w, :erlang.nif_error(:nif_not_loaded)}
  end
end

defmodule Shop.Order do
  defstruct name: nil, tags: [], age: nil
end

defmodule Shop.Line do
  defstruct [:sku, count: 1]
end

defmodule Shop.Note do
  defstruct [:text, :at]
end
'''

# Two test files that each leave a mark and wait for the other's: they pass
# only when alchem test runs them at once (-jobs).
MEET = '''defmodule MeetNAMETest do
  test "meets OTHER" do
    File.write!("DIR/ME.mark", "ME")
    assert(waited("DIR/OTHER.mark", 400))
  end

  def waited(path: string, left: integer): boolean do
    if File.exists?(path) do true else
      if left == 0 do false else
        Process.sleep(50)
        waited(path, left - 1)
      end
    end
  end
end
'''

# Test files that end in another order than they start in (together).
ORDER = {'a': 400, 'b': 0, 'c': 150, 'd': 0, 'e': 200}
ORDERED = '''defmodule OrderNAMETest do
  test "prints ME first" do
    Process.sleep(WAIT)
    IO.puts("ME one")
    assert 1 + 1 == SUM
  end

  test "prints ME again" do
    IO.puts("ME two")
    assert String.length("ME") == 1
  end
end
'''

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


# What mix format keeps (Code.format_string! of Elixir 1.20.5 gives it back
# unchanged): lists, maps, tuples, bitstrings and calls kept one element to a
# line where the source broke them, lines fitted in 98 columns (pipelines,
# calls, the last fn or data, keywords below, operators filled, a <> b <> c
# broken after its first operand), arms below their heads where one was
# written so, f.(x) on any callee, for and if bracketed as written, &f(&1).
# Tuples too long for their line, as they might be written by hand: one
# pass of alchem fmt writes what --check accepts and a second pass leaves
# (#457: a tuple packed with a call of several lines on a line of its own
# was read back as fitting, and joined).
UNSETTLED = r'''defmodule Settle do
  def fill(tree: tuple[string, list[tuple[string, string]]], values: list[string]): option[list[tuple[string, string]]] do
    case tree do
      {"", _} -> none
      {_, attributes} ->
        given = Enum.map(attributes, fn {name, value} ->
          if String.contains?(value, "x") do
            {name, Regex.replace(~r/\x{E000}(\d+)\x{E001}/u, value, fn(found: list[string]): string do
              [_, number] = found
              some(chosen) = Enum.at(values, String.to_integer(number))
              chosen
            end)}
          else
            {name, value}
          end
        end)
        some(given)
    end
  end

  def middle(name: string, values: list[integer]): tuple[string, list[integer], integer] do
    {name, Enum.map(values, fn(value: integer): integer do value * String.length(name) + String.length(name) + 1 end), length(values)}
  end

  def nested(name: string, values: list[integer]): tuple[atom, tuple[string, list[integer]]] do
    {:ok, {name, Enum.filter(Enum.map(values, fn(value: integer): integer do value * 2 end), fn(value: integer): boolean do value > String.length(name) end)}}
  end

  def data(name: string, count: integer): tuple[string, map[string, integer], list[integer]] do
    {name, %{"first of the keys" => count, "second of the keys" => count + 1, "third of the keys" => count + 2}, [count, count]}
  end

  def plain(name: string, count: integer): tuple[string, string, string, string] do
    {String.duplicate(name, count), String.duplicate(name, count + 1), String.duplicate(name, count + 2), name}
  end

  def main() do
    IO.inspect(fill({"a", [{"a", "x0y"}]}, ["one"]))
    IO.inspect(middle("ab", [1, 2]))
    IO.inspect(nested("ab", [1, 2]))
    IO.inspect(data("ab", 1))
    IO.inspect(plain("ab", 1))
  end
end
'''
# A file mix format gives back unchanged, as alchem fmt must too: what the
# parser rewrites as it reads (|| and && and !, a float's spelling, raise and
# assert without brackets, operator atoms, an @type as written, @impl under
# the function before) and a do ... end block an operator goes on from,
# which the parser takes at a statement's place as Elixir does.
KEPT_SPELLED = '''defmodule Spelled do
  use GenServer

  @type pair :: {atom, String.t()}

  @impl true
  def init(x), do: {:ok, x}
  @impl true
  def handle_call(:get, _from, s), do: {:reply, s, s}

  def f(a, b) do
    raise "x"
    n = 1_000 + 0x1F + 1.0e3
    ops = [:>=, :+, :==, :||, :"a b", :<>]
    assert n > 0
    {ops, a || (b && a), !b, !!a}
  end

  def g(c, xs) do
    case xs do
      _ ->
        if c do
          [1]
        else
          []
        end ++ [2]
    end
  end

  def h(c) do
    s = if(c, do: "a", else: "b") <> "x"

    b =
      case c do
        true -> [1]
        _ -> []
      end ++ [3]

    {s, b}
  end
end
'''


# Types as they are written, which alchem fmt gives back as they are: a
# record's type (%{name: type, ...}), which the parser reads as a struct of
# its keys, and Elixir's spellings (String.t(), integer()), which it reads
# as alchem's. The struct was written into the file and the types as read,
# and a second pass wrote the struct again, a type declared twice.
KEPT_TYPED = '''defmodule Typed do
  @type person :: %{name: String.t(), age: integer}

  struct Pair do
    left: String.t()
    right: list[integer()]
  end

  defprotocol Sized do
    def size(value: t): integer()
    def label(value, lead: String.t()): String.t()
  end

  defimpl Sized, for: integer() do
    def size(value): integer() do
      value
    end

    def label(value: integer(), lead: String.t()): String.t() do
      lead <> to_string(value)
    end
  end

  def make(name: String.t(), age: integer): person do
    %{name: name, age: age}
  end

  def describe(p: %{name: String.t(), age: integer}): String.t() do
    "#{p.name} (#{p.age})"
  end

  def older(p: person, years: non_neg_integer()): %{name: String.t(), age: integer} do
    %{p | age: p.age + years}
  end

  def lengths(words: list[String.t()]): map[String.t(), integer()] do
    count = fn(word: String.t()): integer() do
      String.length(word)
    end

    Map.new(words, fn word -> {word, count.(word)} end)
  end

  def main() do
    ann: %{name: String.t(), age: integer} = make("Ann", 31)
    IO.puts(describe(older(ann, 2)))
    total: integer() = Enum.sum(Map.values(lengths(["a", "bcd"])))
    pair = %Pair{left: "l", right: [total]}
    IO.inspect({pair.left, pair.right})
    IO.puts(Sized.label(Sized.size(3), "n"))
  end
end
'''


# A with clause's guard (pattern when guard <- value), which alchem fmt
# left out: the formatted program took the else where it had gone on.
KEPT_WITH = '''defmodule Guarded do
  def parse(text) do
    with {n, ""} when n >= 0 <- Integer.parse(text) do
      {:ok, n}
    else
      _ -> :error
    end
  end

  def both(m) do
    with {:ok, x} when is_integer(x) <- Map.fetch(m, "x"),
         # The second differs from the first.
         {:ok, y} when y != x and y > 0 <- Map.fetch(m, "y"),
         z when z > 0 <- x + y do
      {:ok, z}
    else
      _ -> :error
    end
  end

  def short(x), do: with(n when n > 1 <- x, do: n + 1)

  def main() do
    IO.inspect({parse("7"), parse("-7"), parse("x")})
    IO.inspect({both(%{"x" => 1, "y" => 2}), both(%{"x" => 1, "y" => 1}), both(%{"x" => 1})})
    IO.inspect({short(5), short(1)})
  end
end
'''


# A do: whose value is a block of many lines, and an if as a keyword's
# value, as mix format writes them (mix format gives the text back as it
# is).
KEPT_KEYWORD_BLOCKS = '''defmodule F do
  def collect(n) do
    for _ <- 1..n,
        do:
          (receive do
             {:v, x} -> x
           end)
  end

  def pick(x),
    do:
      (case x do
         1 -> :one
         _ -> :other
       end)

  def short(x), do: if(x, do: 1, else: 2)
end
'''

KEPT_FITTING = r'''defmodule Fit1 do
  def main() do
    m = %{
      a: 1,
      b: 2
    }

    l = [
      1,
      2,
      3
    ]

    t = {1, 2}
    kw = [a: 1, b: 2]

    call(
      1,
      2
    )

    call2(
      1,
      2
    )

    s = %S{a: 1, b: 2}

    x =
      Enum.map([1, 2, 3], fn x -> x * 2 end)
      |> Enum.filter(fn x -> rem(x, 2) == 0 end)
      |> Enum.sum()

    y =
      some_function_with_a_long_name(
        argument_number_one,
        argument_number_two,
        argument_number_three,
        four
      )

    z =
      Enum.map(list_of_things, fn thing ->
        do_something_with(thing) |> and_then_another_thing()
      end)

    w =
      outer(
        Enum.map(list, fn x ->
          x + 1
        end)
      )

    v = get_fun().(1)
    u = map.key.(2)
    r = for x <- [1, 2], do: x
    q = f(a, b: 1)

    IO.puts(
      "a very long string literal that goes past the line width for sure #{x} and more text here"
    )
  end
end

defmodule Fit2 do
  def main() do
    x =
      Enum.map(list, fn x ->
        x + 1
      end)

    y = Enum.map(list, fn x -> x + 1 end)

    z =
      f(1, %{
        a: 1
      })

    IO.inspect(
      Enum.map(list, fn x ->
        x + 1
      end)
    )

    t = [1, 2] |> Enum.map(fn x -> x end)

    u =
      a_long_function_name_number_one(argument_one) <>
        a_long_function_name_two(argument_two) <> "tail"

    v =
      some_call(argument_one, argument_two, keyword_one: value_one, keyword_two: value_two, k3: 3)

    Enum.each(list, fn x ->
      IO.puts("this is a long line that will not fit with everything here #{x}")
    end)

    w = %{alpha: "a long string value one", beta: "a long string value two", gamma: "three!"}
  end
end

defmodule Fit3 do
  def main() do
    t = [1, 2] |> Enum.map(fn x -> x end) |> Enum.sum()

    u =
      [1, 2]
      |> Enum.sum()

    v =
      [1, 2]
      |> Enum.map(fn x -> x end)
      |> Enum.sum()

    [1, 2] |> Enum.map(fn x -> x end) |> Enum.sum() |> IO.inspect()

    w =
      1 +
        2

    x =
      foo(
        bar(
          1,
          2
        )
      )

    y =
      """
      text
      """
      |> String.trim()
  end
end

defmodule Fit4 do
  def main() do
    case x do
      {:ok, d} ->
        check(d)

      _ ->
        false
    end

    case y do
      1 -> :one
      _ -> :other
    end

    case z do
      1 ->
        :one

      _ ->
        :other
    end

    f = fn
      1 ->
        :a

      _ ->
        :b
    end

    cond do
      a ->
        1

      true ->
        2
    end
  end
end

defmodule Fit5 do
  def main() do
    a = 1
    # comment
    IO.puts("x")
    b = 2
    # c2
    c = [
      1
    ]

    # c3
    d = 4
  end
end

defmodule Fit6 do
  def main() do
    f(1)
    f(x)

    f(
      1,
      2
    )

    f(
      1,
      2
    )

    g([1])

    h(
      "s",
      1
    )
  end
end

defmodule Fit7 do
  def main() do
    f = fn <<c, _::binary>> -> c end
    g = &"item#{&1}"
    h = & &1
    k = &String.length(&1)

    IO.inspect(
      {Task.child_spec(fn -> 1 end).restart,
       Supervisor.child_spec(Agent.child_spec(fn -> 1 end), id: :other).id}
    )

    IO.inspect(for n <- [1, 2], do: n)
    z = for(n <- [1, 2], do: n)

    if(1 > 0) do
      :ok
    end

    Supervisor.start_link([{Agent, fn -> 5 end}, {Task, fn -> Process.sleep(100) end}],
      strategy: :one_for_one
    )

    {f, g, h, k, z}
  end
end
'''


# A package's file that matches the library's tagged results (#402).
PACKAGED = '''defmodule Tagged do
  def parsed(text: string): integer do
    case Base.decode64(text) do
      {:ok, raw} -> byte_size(raw)
      :error -> -1
    end
  end

  def held(): integer do
    {:ok, agent} = Agent.start(fn -> 7 end)
    Agent.get(agent, fn n -> n end)
  end

  def both(count: string, coded: string): tuple[integer, integer] do
    {{n, ""}, {:ok, raw}} = {Integer.parse(count), Base.decode64(coded)}
    {n, byte_size(raw)}
  end
end
'''


FLUNK_MARK = '''defmodule FlunkMarkTest do
  def two(), do: 2

  test "a flunk with a runtime failure's text" do
    assert_raise(ExUnit.AssertionError, fn -> flunk("bad argument in arithmetic expression") end)
  end

  test "the runtime failure itself, in another test" do
    assert_raise(ArithmeticError, fn -> two() / (two() - 2) end)
  end
end
'''


# A module whose documentation holds examples of each kind, the tests doctest
# makes of it and of the module within it, and what is said of an example
# changed: at LINE, the changed one's.
DOCUMENTED = '''defmodule M do
  @moduledoc """
  Examples.
  """

  @doc """
  Doubles a number.

      alx> M.double(4)
      8
      alx> n = M.double(1)
      alx> M.double(n) # twice
      4
      alx> n = n + 1
      3
  """
  def double(n), do: n * 2

  @doc ~S"""
  Reads what a text starts with.

      alx> M.parsed("12x")
      {12, "x"}

      alx> M.parsed("\\\\")
      :error
  """
  @spec parsed(String.t()) :: {integer, String.t()} | :error
  def parsed(text), do: Integer.parse(text)

  @doc """
  A date.

      alx> M.day("a")
      {:error, :invalid_format}
      alx> {:ok, day} = M.day("2026-12-22")
      {:ok, ~D[2026-12-22]}
      alx> day.year
      2026
  """
  def day(text), do: Date.from_iso8601(text)

  @doc """
  A number or nothing.

      alx> M.small(1)
      1

      alx> M.small(9)
      nil
      alx> M.small(9) == nil
      true
  """
  def small(n), do: if(n < 5, do: n)

  @doc """
  Past 64 bits.

      alx> M.power(100)
      1267650600228229401496703205376
      alx> M.power(3)
      8
      alx> [M.power(70), M.power(65)]
      [1180591620717411303424, 36893488147419103232]
  """
  def power(n), do: Integer.pow(BigInt.new(2), n)

  @doc """
  Fails.

      alx> M.failed(1)
      ** (ArgumentError) no 1

      alx> M.failed(12)
      ** (ArgumentError) no ...
      alx> 1 + 1
      2
  """
  def failed(n), do: if(n > 0, do: raise(ArgumentError, "no #{n}"), else: n)

  @doc "On one line.\\n\\n    alx> M.shown(:a)\\n    \\"a\\"\\n    alx> M.shown(:b)\\n    \\"b\\""
  def shown(name), do: Atom.to_string(name)

  @doc """
  Over several lines, with another module's struct.

      alx> prices =
      ...>   Enum.map([1, 2], fn n ->
      ...>     Price.of(n * 100)
      ...>   end)
      alx> M.total(prices)
      %{
        cents: 300,
        tax: 60
      }
      alx> Price.Tax.rate()
      20
  """
  def total(prices) do
    cents = Enum.sum(Enum.map(prices, fn p -> p.cents end))
    %{cents: cents, tax: div(cents * 20, 100)}
  end

  @doc """
  No example of what it gives, which only runs.

      alx> M.run()
  """
  def run(), do: :ok

  @doc """
  No example at all.
  """
  def plain(), do: 1

  defmodule Inner do
    @doc """
    Within a module.

        alx> M.Inner.one()
        1
    """
    def one(), do: 1
  end
end
'''
# A module documented as Elixir's are: examples after iex>, in the @moduledoc
# and in a @doc, and in a module within it.
DOCUMENTED_ELIXIR = '''defmodule Calc do
  @moduledoc """
  Sums.

      iex> Calc.add(1, 2)
      3
      alx> Calc.twice(0)
      0
  """

  @doc """
  Adds two numbers.

      iex> Calc.add(2, 2)
      4
      iex> sum = Calc.add(1, 1)
      iex> sum + 1
      3
  """
  def add(a, b), do: a + b

  @doc """
  Twice a number.

      iex> Calc.add(1, 2)
      ...> |> Calc.twice()
      ...> |> Calc.twice()
      12
  """
  def twice(n), do: n * 2

  # No examples: no test.
  @doc """
  Nothing.
  """
  def none(), do: 0

  defmodule Half do
    @moduledoc """
    Halves.

        iex> Calc.Half.of(8)
        4
    """

    @doc """
    Half a number.

        iex> Calc.Half.of(3)
        1
    """
    def of(n), do: div(n, 2)
  end
end
'''

DOCUMENTED_TESTS = ['M.double/1', 'M.parsed/1', 'M.day/1', 'M.small/1', 'M.power/1', 'M.failed/1', 'M.shown/1', 'M.total/1', 'M.run/0', 'M.Inner.one/0', 'after']
DOC_PLACES = [
    # What gives another value than the example says.
    ('M.double(4)\n      8', 'M.double(4)\n      9', 'm.alc:9:4: assertion failed'),
    ('M.parsed("12x")', 'M.parsed("13x")', 'm.alc:LINE:4: assertion failed'),
    ('M.Inner.one()\n        1', 'M.Inner.one() + 1 - 1 + 1\n        1', 'm.alc:120:6: assertion failed'),
    ('alx> M.shown(:b)', 'alx> M.shown(:c)', 'm.alc:LINE:'),
    # A value inspect writes, which is compared as inspect writes it.
    ('alx> M.run()', 'alx> M.run()\n      #Run<ok>', 'left:  ":ok"\n          right: "#Run<ok>"'),
    # What the checker refuses, in what is asked and in what is expected.
    ('M.small(1)', 'M.smaller(1)', 'm.alc:LINE:12: undefined function M.smaller'),
    ('M.day("a")', 'M.day(five)', 'm.alc:LINE:18: undefined binding five'),
    ('...>     Price.of(n * 100)', '...>     Price.of(n * many)', 'm.alc:LINE:29: undefined binding many'),
    ('        cents: 300,', '        cents: three,', 'm.alc:LINE:16: undefined binding three'),
    ('alx> M.run()', 'alx> M.run(', 'm.alc:'),
    # An exception that is another, has another message, or does not come.
    ('(ArgumentError) no 1', '(ArgumentError) no 2', 'Wrong message for ArgumentError'),
    ('(ArgumentError) no 1', '(RuntimeError) no 1', 'Expected exception RuntimeError but got ArgumentError (no 1)'),
    ('(ArgumentError) no ...', '(ArgumentError) yes ...', 'Wrong message for ArgumentError'),
]


def verify(compiler, part=None):
    """part 'checks' is what is checked of single programs and commands,
    'suites' (the gate suites, harness/suites.py) the test files, the
    programs of tests/programs, the tests of examples/kv and the library's
    coverage; with none, both (macOS, scripts/verify-darwin.py). Two gates,
    so that the suites, which wait for an alchem of their own, do not hold
    the checks' gate and its few threads."""
    # The type matrices are what their generator writes from its table: a
    # cell changes there, not in a module.
    # So are the modules of the library's forms (generate-library-variants).
    for generator in ('generate-type-matrices.py', 'generate-library-variants.py', 'generate-bigint-tests.py'):
        stale = subprocess.run(['python3', str(ROOT / 'scripts' / generator), '--check'], capture_output=True, text=True)
        assert stale.returncode == 0, stale.stdout + stale.stderr
    spec = spec_from_file_location('build_alchem', ROOT / 'scripts/build-alchem.py')
    builder = module_from_spec(spec)
    spec.loader.exec_module(builder)
    with tempfile.TemporaryDirectory(prefix='alchem-fixtures-') as top:
        base = Path(top).resolve()
        alchem = base / 'alchem'
        target = builder.platform_of(compiler)
        env = {'PATH': '/usr/bin:/bin', 'HOME': str(base)}
        # The test files, the programs of tests/programs and the tests of
        # examples/kv run once, with the alchem whose library counts the
        # functions run (harness/library_coverage.py, whose floor is
        # checked below), made while the checks before them run. It counts
        # with Linux x86-64's system calls: elsewhere alchem itself runs
        # them and nothing is counted. In the nightly and requested runs
        # alchem as it is released runs the test files as well.
        counts = part != 'checks' and sys.platform == 'linux' and target == 'linux/amd64'
        every = os.environ.get('ALCHEM_EVERY_GATE') == '1'
        # In a pull request the Linux x64 suites use only the counting
        # command. The checks gate and the nightly second pass use both
        # the ordinary command and its own environment.
        if part != 'suites' or not counts or every:
            builder.build(compiler, alchem, target.startswith('darwin/'))
        if counts:
            library_coverage.examples()
            library_coverage.module_examples()
        if part == 'suites':
            elixir_programs.examples()
        hits = base / 'hits'
        making = ThreadPoolExecutor(1)
        made = making.submit(library_coverage.counting, compiler, base) if counts else None

        def suites():
            """(the alchem that runs the suites, its environment)."""
            return (made.result()[0], dict(env, ALCHEM_LIBRARY_COVER=str(hits))) if counts else (alchem, env)

        def check(path):
            done = subprocess.run([str(alchem), 'check', str(path)], capture_output=True, text=True, env=env, timeout=600)
            assert done.returncode == 0, (str(path), done.stdout + done.stderr)
        # (The test files of tests/fixtures are not checked here: the suites
        # compile each of them, which checks it as alchem check does, and
        # fail where one does not compile.)
        # (Nor the programs of tests/programs themselves, which the suites
        # compile and run: the modules in its directories are checked.)
        alone = [path for folder in ('examples', 'native/tests/fixtures', 'native/tests/programs') for path in sorted((REPOSITORY / folder).rglob('*.alc'))
                 if 'import "' not in path.read_text() and not (folder == 'native/tests/fixtures' and path.name.endswith('_test.alc')) and not (folder == 'native/tests/programs' and path.parent == REPOSITORY / folder)]
        assert len(alone) > 10, len(alone)

        # Every case below is a program of its own in a directory of its own:
        # they run side by side (harness/threads.py) and are checked in the
        # order they are written here.
        def program(name, source, command, expected):
            work = base / 'work' / name
            work.mkdir(parents=True)
            (work / 'm.alc').write_text(source)
            done = subprocess.run([str(alchem), *command, 'm.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
            return work, done

        def references():
            # Every reference in one program, compiled once: each bound to
            # a name of its own, with and without its count, and called.
            body = [line for k, (name, arguments, _) in enumerate(REFERENCES) for line in (f'f{k} = &{name}', f'IO.inspect(f{k}({arguments}))', f'g{k} = &{name}/{1 + arguments.count(", ")}', f'IO.inspect(g{k}({arguments}))')]
            _, done = program('references', 'defmodule M do\n  def main() do\n' + ''.join(f'    {line}\n' for line in body) + '  end\nend\n', ['run'], None)
            expected = ''.join(optioned(f'{shown}\n{shown}\n') for _, _, shown in REFERENCES)
            assert (done.returncode, done.stdout, done.stderr) == (0, expected, ''), ([(name, got) for (name, _, _), got in zip(REFERENCES, done.stdout.split('\n')[::2])], done)

        def held():
            # A branch with a list that starts with none takes its type from the
            # other branch.
            lines = ['a = if true do [none, some(1)] else [some(2)] end', 'b = case 1 do\n      1 -> [none]\n      _ -> [some(2)]\n    end',
                     'c = cond do\n      true -> [none, some(1.5)]\n      true -> [some(1.0)]\n    end', 'd = try do\n      [none]\n    rescue\n      _ -> [some("x")]\n    end',
                     'e = if false do [some(:a)] else [none] end', 'IO.inspect({a, b, c, d, e})']
            _, done = program('held', 'defmodule M do\n  def main() do\n' + ''.join(f'    {line}\n' for line in lines) + '  end\nend\n', ['run'], None)
            assert (done.returncode, done.stdout, done.stderr) == (0, '{[nil, 1], [nil], [nil, 1.5], [nil], [nil]}\n', ''), done

        def kept():
            work, done = program('kept', KEPT, ['fmt'], None)
            assert done.returncode == 0 and (work / 'm.alc').read_text() == KEPT, (done, (work / 'm.alc').read_text())

        def kept_guards():
            work, done = program('kept_guards', KEPT_GUARDS, ['fmt'], None)
            assert done.returncode == 0 and (work / 'm.alc').read_text() == KEPT_GUARDS, (done, (work / 'm.alc').read_text())

        def kept_fitting():
            work, done = program('kept_fitting', KEPT_FITTING, ['fmt'], None)
            assert done.returncode == 0 and (work / 'm.alc').read_text() == KEPT_FITTING, (done, (work / 'm.alc').read_text())

        def kept_functions():
            work, done = program('kept_functions', KEPT_FUNCTIONS, ['fmt'], None)
            assert done.returncode == 0 and (work / 'm.alc').read_text() == KEPT_FUNCTIONS, (done, (work / 'm.alc').read_text())

        def kept_forms():
            work, done = program('kept_forms', KEPT_FORMS, ['fmt'], None)
            assert done.returncode == 0 and (work / 'm.alc').read_text() == KEPT_FORMS, (done, (work / 'm.alc').read_text())

        def kept_keyword_blocks():
            work, done = program('kept_keyword_blocks', KEPT_KEYWORD_BLOCKS, ['fmt'], None)
            assert done.returncode == 0 and (work / 'm.alc').read_text() == KEPT_KEYWORD_BLOCKS, (done, (work / 'm.alc').read_text())

        def refused_logic():
            # || and && in a guard are refused as Elixir refuses them. (or
            # and and of a value of another type on the left compile and
            # raise BadBooleanError, as Elixir's: tests/elixir/logic_non_booleans.)
            cases = [('guard_or', 'defmodule M do\n  def f(x) when x > 1 || x < -1, do: 1\n  def f(_), do: 0\n  def main() do\n    IO.inspect(f(3))\n  end\nend\n', 'm.alc:2:23: unsupported syntax: invalid expression in guard, || is not allowed in guards'),
                     ('guard_and', 'defmodule M do\n  def main() do\n    case 3 do\n      x when x > 1 && x < 9 -> IO.puts("in")\n      _ -> IO.puts("out")\n    end\n  end\nend\n', 'm.alc:4:20: unsupported syntax: invalid expression in guard, && is not allowed in guards'),
                     # A with on one line takes its else: as arms in
                     # brackets, as Elixir's does.
                     ('with_else_bare', 'defmodule M do\n  def main() do\n    IO.inspect(with {:ok, v} <- {:ok, 1}, do: v, else: 0)\n  end\nend\n', 'm.alc:3:56: unsupported syntax: the else: of a with written on one line is its arms in brackets, else: (pattern -> value)')]
            for name, source, said in cases:
                _, done = program('refused-' + name, source, ['check'], None)
                assert done.returncode != 0 and said in done.stdout + done.stderr, (name, done.stdout, done.stderr)

        def refused_scripts():
            # A script's place is the file's own, on its first line too,
            # where its statements are read as a module's main: with no
            # module, and after the modules of one.
            cases = [('script_first', 'x = [1, fn -> 2 end]\nIO.inspect(x)\n', 'm.exs:1:9: expected integer, found fn[integer]'),
                     ('script_later', 'IO.puts("a")\nx = [1, fn -> 2 end]\n', 'm.exs:2:9: expected integer, found fn[integer]'),
                     ('script_tail', 'defmodule M do\n  def f, do: 1\nend\nx = [1, fn -> 2 end]\nIO.inspect(x)\n', 'm.exs:4:9: expected integer, found fn[integer]')]
            # (And with statements before a module, of one line or of
            # several, between two modules, and in a module that stands
            # after statements: each on the line it is written on.)
            before = 'defmodule M do\n  def f, do: 1\nend\n'
            cases += [('script_before', 'IO.puts("a")\nx = [1, fn -> 2 end]\n' + before + 'IO.inspect(x)\n', 'm.exs:2:9: expected integer, found fn[integer]'),
                      ('script_before_lines', 'y = [0,\n  0]\nx = [1, fn -> 2 end]\n' + before + 'IO.inspect({x, y})\n', 'm.exs:3:9: expected integer, found fn[integer]'),
                      ('script_after_lines', 'y = [0,\n  0]\nIO.inspect(y)\n' + before + 'x = [1, fn -> 2 end]\nIO.inspect(x)\n', 'm.exs:7:9: expected integer, found fn[integer]'),
                      ('script_between', before + 'IO.inspect(M.f())\ndefmodule N do\n  def g, do: 2\nend\nx = [1, fn -> 2 end]\nIO.inspect(x)\n', 'm.exs:8:9: expected integer, found fn[integer]'),
                      ('script_module_after', 'y = [0,\n  0]\nIO.inspect(y)\ndefmodule M do\n  def f, do: [1, fn -> 2 end]\nend\nIO.inspect(M.f())\n', 'm.exs:5:18: expected integer, found fn[integer]')]
            for name, source, said in cases:
                work = base / 'work' / name
                work.mkdir(parents=True)
                (work / 'm.exs').write_text(source)
                done = subprocess.run([str(alchem), 'm.exs'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
                assert done.returncode != 0 and said in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            # What fails as such a script runs is said on its line too, as
            # Elixir says it (m.exs:N: (file), and m.exs:N: T.bad/1), after
            # what the statements before it printed: the lines here are
            # those Elixir 1.20.5 gives for the same files.
            module = 'defmodule T do\n  def id(n), do: n\n  def bad(n) do\n    {:ok, v} = {:error, n}\n    v\n  end\nend\n'
            runs = [('failed_before', 'IO.puts("one")\n{:ok, v} = {:error, 2}\n' + module + 'IO.inspect(T.id(v))\n', 'one\n', ['m.exs:2:1: no match of right hand side value', 'at Main.main (m.exs:2)']),
                    ('failed_before_lines', 'x = [1,\n  2]\n{:ok, v} = {:error, x}\n' + module + 'IO.inspect(T.id(v))\n', '', ['m.exs:3:1: no match of right hand side value', 'at Main.main (m.exs:3)']),
                    ('failed_after_lines', 'x = [1,\n  2]\nIO.inspect(x)\n' + module + 'IO.inspect(T.id(1))\n{:ok, v} = {:error, T.id(3)}\nIO.inspect(v)\n', '[1, 2]\n1\n', ['m.exs:12:1: no match of right hand side value', 'at Main.main (m.exs:12)']),
                    ('failed_within', 'x = [1,\n  2]\nIO.inspect(x)\n' + module + 'IO.inspect(T.bad(2))\n', '[1, 2]\n', ['m.exs:7:5: no match of right hand side value', 'at T.bad (m.exs:7)', 'at Main.main (m.exs:11)']),
                    ('ran_between', 'IO.puts("one")\nx = [1,\n  2]\n' + module + 'IO.inspect(T.id(x))\ndefmodule U do\n  def twice(n), do: n * 2\nend\nIO.inspect(U.twice(T.id(3)))\n', 'one\n[1, 2]\n6\n', [])]
            for name, source, printed, said in runs:
                work = base / 'work' / name
                work.mkdir(parents=True)
                (work / 'm.exs').write_text(source)
                done = subprocess.run([str(alchem), 'm.exs'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
                # (A trace names the file by the path it was read from.)
                shown = done.stderr.replace(str(work) + '/', '')
                assert (done.returncode != 0) == (said != []) and done.stdout == printed and all(line in shown for line in said), (name, done.stdout, done.stderr)

        def refused_keys():
            # A map whose keys are of several types, where it is refused
            # (spec/alchem-mixed-keys.md): each said with its place.
            keyed = '    m = %{1 => :a, d: :e}\n'
            cases = [('tuple_key', '    IO.inspect(%{{1, 2} => :a, 3 => :b})\n', "m.alc:3:16: a map's keys are of several types only where each is an integer, float, string, atom or boolean; these mix tuple[integer,integer] and integer (spec/alchem-mixed-keys.md)"),
                     ('keyword_update', keyed + '    IO.inspect(%{m | d: :f})\n', 'm.alc:4:22: a key written key: in an update of a map whose keys are of several types: write it :key => (spec/alchem-mixed-keys.md)'),
                     ('map_new', keyed + '    IO.inspect(Map.new(m, fn {k, v} -> {k, v} end))\n', 'm.alc:4:16: Map.new of a map whose keys are of several types is not taken yet (spec/alchem-mixed-keys.md)'),
                     ('set_keys', keyed + '    IO.inspect(MapSet.new(Map.keys(m)))\n', 'm.alc:4:16: MapSet.new of values of several types (integers, floats, strings, atoms or booleans together) is not taken: a set holds values of one type (spec/alchem-mixed-keys.md)'),
                     # A map of values of several types read with a key
                     # that is not written: the values of plain types
                     # alone, as one read gives one type.
                     ('record_variable_key', '    m = %{a: [1], b: "x"}\n    k = :a\n    IO.inspect(m[k])\n', "m.alc:5:17: a key that is not written reads a map whose values are of several types, list[integer], string: Alchem gives such a read one type, of the values' if they are of plain types; write the key, m[:key], or a case of the key"),
                     ('inspect_limit', keyed + '    IO.inspect(m, limit: 2)\n', 'm.alc:4:5: a map whose keys are of several types is inspected with no options, or with pretty:, width: and label:, in a map, a list, a tuple or a struct that does not hold itself: found it in map[Binary.switch,atom] (spec/alchem-mixed-keys.md)')]
            for name, body, said in cases:
                _, done = program('refused-' + name, 'defmodule M do\n  def main() do\n' + body + '  end\nend\n', ['check'], None)
                assert done.returncode != 0 and said in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            # A struct that holds such a map and itself: inspect does not
            # reach into it, and says so where it stands.
            chain = ('defmodule Link do\n  defstruct [:m, :next]\nend\n\ndefmodule M do\n  def main() do\n'
                     '    a = %Link{m: %{:a => 1, "b" => 2}, next: nil}\n    IO.inspect(%Link{m: %{:a => 3, "b" => 4}, next: a})\n  end\nend\n')
            _, done = program('refused-keyed_chain', chain, ['check'], None)
            said = 'm.alc:8:5: a map whose keys are of several types is inspected with no options, or with pretty:, width: and label:, in a map, a list, a tuple or a struct that does not hold itself: found it in Link.Link (spec/alchem-mixed-keys.md)'
            assert done.returncode != 0 and said in done.stdout + done.stderr, ('keyed_chain', done.stdout, done.stderr)

        def refused_tested():
            # A type test, or == nil, of a value whose type each call gives
            # (a type variable): refused with its place and what to write,
            # not answered false when compiling.
            told = " tests a value whose type each call gives, which is not known when compiling; tell the values apart in clauses (def f(x) when "
            cases = [('tested_written', 'defmodule M do\n  def f(x: a): boolean do\n    is_integer(x)\n  end\n  def main() do\n    IO.inspect(f(1))\n  end\nend\n', 'm.alc:3:5: is_integer(x)' + told + 'is_integer(x) -> ...), or write the parameter\'s type'),
                     ('nil_written', 'defmodule M do\n  def f(x: a): boolean do\n    x == nil\n  end\n  def main() do\n    IO.inspect(f(1))\n  end\nend\n', 'm.alc:3:7: x == nil' + told + 'is_nil(x) -> ...), or write the parameter\'s type'),
                     ('tested_given', 'defmodule M do\n  def f(x), do: is_integer(x)\n  def main() do\n    IO.inspect(f(1))\n    IO.inspect(f("a"))\n  end\nend\n', 'm.alc:2:17: is_integer(x)' + told),
                     ('nil_given', 'defmodule M do\n  def missing(list), do: Enum.count(list, fn x -> x == nil end)\n  def main() do\n    IO.inspect(missing([1, 2]))\n    IO.inspect(missing(["a"]))\n  end\nend\n', 'm.alc:2:53: x == nil' + told)]
            # && and || of a value that may be false or nil, where the
            # types cannot say what Elixir's give (false, nil or the other
            # value): refused with their place, not given the other value.
            depends = ' depends on whether it is nil or false; test it in a case: nil -> ..., false -> ...'
            cases += [('and_held', 'defmodule M do\n  def f(m) do\n    Map.get(m, :k) && "on"\n  end\n  def main() do\n    IO.inspect(f(%{k: false}))\n  end\nend\n',
                       'm.alc:3:20: && of a value that may be false or nil and a value that is no boolean gives false, nil or that value; write it as a case'),
                      ('or_message', 'defmodule M do\n  def f() do\n    receive do\n      x -> x || :none\n    end\n  end\n  def main() do\n    send(self(), false)\n    IO.inspect(f())\n  end\nend\n',
                       'm.alc:4:14: || of a AlchemMessages.message' + depends),
                      # (Of numbers, texts and booleans alone, [1, "a", false],
                      # each is told as it runs: cycle_accumulators.alc.)
                      ('if_mixed', 'defmodule M do\n  def f(l) do\n    Enum.map(l, fn x -> if x do 1 else 0 end end)\n  end\n  def main() do\n    IO.inspect(f([1, {:a, 2}, false]))\n  end\nend\n',
                       'm.alc:3:25: if of a (integer | {:a, integer} | boolean)' + depends)]
            for name, source, said in cases:
                _, done = program('refused-' + name, source, ['check'], None)
                assert done.returncode != 0 and said in done.stdout + done.stderr, (name, done.stdout, done.stderr)

        def refused_dotted():
            # f.() calls the function a variable holds, never the module's
            # function f, as Elixir's does: of no variable f, Elixir's
            # undefined variable, refused with its place and what to write.
            source = 'defmodule M do\n  def f(), do: 5\n  def main() do\n    IO.inspect(f.())\n  end\nend\n'
            _, done = program('refused-dotted_module', source, ['check'], None)
            said = 'm.alc:4:16: undefined variable f: f.(...) calls the function a variable holds; the module\'s function is called as f(...)'
            assert done.returncode != 0 and said in done.stdout + done.stderr, ('dotted_module', done.stdout, done.stderr)

        def refused_silent():
            # What the types cannot tell, where Elixir's answer differs by
            # the value: refused with its place, not answered wrongly or
            # left waiting.
            waits = '    receive do\n      %s -> IO.inspect(x)\n    end\n'
            sent = '    send(self(), %s)\n    send(self(), %s)\n'
            cases = [('receive_either', sent % ('{:v, 1}', '{:v, "s"}') + waits % '{:v, x}',
                      'm.alc:6:7: the program sends {:v, string} and {:v, integer}, and this arm would take one of the two alone: say which with a guard'),
                     ('receive_lists', sent % ('[1]', '["s"]') + waits % '[x | _]', 'm.alc:6:7: a list pattern here takes any of the 2 types of list the program sends'),
                     ('receive_tuples', sent % ('{1, 2}', '{1, "s"}') + waits % '{_, x}', 'm.alc:6:7: a tuple pattern here takes one of the tuples of 2 places the program has'),
                     ('stream_tested', '    IO.inspect(is_map(Stream.map([1], fn x -> x end)))\n', 'm.alc:3:16: is_map of a stream is not known here'),
                     ('task_tested', '    IO.inspect(Enum.map([Task.async(fn -> 1 end)], fn t -> is_pid(t) end))\n', 'm.alc:3:60: is_pid of a task is not known here'),
                     ('not_in_in', '    IO.inspect(1 not in [2] in [true])\n', 'brackets')]
            for name, body, said in cases:
                _, done = program('refused-' + name, 'defmodule M do\n  def main() do\n' + body + '  end\nend\n', ['check'], None)
                assert done.returncode != 0 and said in done.stdout + done.stderr, (name, done.stdout, done.stderr)

        def refused_not_lists():
            # List's functions take a list and Map.to_list a map, as
            # Elixir's do: anything else given to them is refused with its
            # place, where Elixir raises FunctionClauseError (BadMapError
            # for Map.to_list, ArgumentError for length).
            cases = [('list_map', 'List.foldl(%{a: 1}, 0, fn {_, v}, acc -> acc + v end)', 'm.alc:3:27: argument type mismatch for List.foldl: expected list[a], found map[atom,integer]'),
                     ('list_range', 'List.foldl(1..3, 0, fn x, acc -> acc + x end)', 'm.alc:3:28: argument type mismatch for List.foldl: expected list[a], found Range'),
                     ('list_set', 'List.insert_at(MapSet.new([1]), 0, 2)', 'm.alc:3:31: argument type mismatch for List.insert_at: expected list[a], found set[integer]'),
                     ('list_delete', 'List.delete(%{a: 1}, {:a, 1})', 'm.alc:3:28: argument type mismatch for List.delete: expected list[a], found map[atom,integer]'),
                     ('map_list', 'Map.to_list([a: 1])', 'm.alc:3:28: argument type mismatch for Map.to_list: expected map[k,v], found list[tuple[atom,integer]]'),
                     # MapSet.to_list takes a set, as Elixir's does.
                     ('set_list', 'MapSet.to_list([1000])', 'm.alc:3:31: argument type mismatch for MapSet.to_list: expected set[a], found list[integer]'),
                     ('set_map', 'MapSet.to_list(%{1 => 2})', 'm.alc:3:31: argument type mismatch for MapSet.to_list: expected set[a], found map[integer,integer]'),
                     ('set_range', 'MapSet.to_list(1..3)', 'm.alc:3:32: argument type mismatch for MapSet.to_list: expected set[a], found Range'),
                     # length takes a list alone, as Elixir's does, which
                     # raises ArgumentError for a map or a tuple: their
                     # sizes are map_size's and tuple_size's.
                     ('length_map', 'length(%{a: 1})', "m.alc:3:16: length requires a list, found map[atom,integer]: a map's size is map_size(map)"),
                     ('length_keyed', 'length(Map.put(%{"a" => 1}, "b", 2))', "m.alc:3:16: length requires a list, found map[string,integer]: a map's size is map_size(map)"),
                     ('length_tuple', 'length({1, "a"})', "m.alc:3:16: length requires a list, found tuple[integer,string]: a tuple's size is tuple_size(tuple)"),
                     ('length_unit', 'length({})', "m.alc:3:16: length requires a list, found tuple[]: a tuple's size is tuple_size(tuple)"),
                     ('length_held', 'length(Map.get(%{a: {1, 2}}, :a))', "m.alc:3:16: length requires a list, found tuple[integer,integer]: a tuple's size is tuple_size(tuple)"),
                     ('length_set', 'length(MapSet.new([1]))', 'm.alc:3:16: length requires a list, found set[integer]'),
                     ('length_text', 'length("abc")', 'm.alc:3:16: length requires a list, found string'),
                     # Integer.undigits, List.flatten and List.zip take a list
                     # too, as Elixir's do (FunctionClauseError for a range,
                     # a set or a stream); a list of the other is Enum.to_list's.
                     ('undigits_range', 'Integer.undigits(1..3)', 'm.alc:3:34: expected list[integer], found Range: Enum.to_list makes a list of it'),
                     ('undigits_set', 'Integer.undigits(MapSet.new([1]), 2)', 'm.alc:3:33: expected list[integer], found set[integer]: Enum.to_list makes a list of it'),
                     ('undigits_stream', 'Integer.undigits(Stream.map([1], fn d -> d end))', 'm.alc:3:33: expected list[integer], found stream[integer]: Enum.to_list makes a list of it'),
                     ('flatten_stream', 'List.flatten(Stream.map([[1]], fn d -> d end))', 'argument type mismatch for List.flatten: expected list[list[a]], found stream[list[integer]]: Enum.to_list makes a list of it'),
                     # List.flatten takes out every level of lists, as
                     # Elixir's does, of a list of one type: lists nested
                     # to different depths (a list of values of several
                     # types, whose lists it does not take apart), and nil
                     # beside lists (of which Elixir's keeps nil and takes
                     # out the lists), are refused with why, as is a tail
                     # of another type.
                     ('flatten_mixed', 'List.flatten([1, [2, [3]]])', "m.alc:3:29: List.flatten of a list of values of several types, whose values may be lists: Elixir's takes the values out of those lists too, which Alchem's does not; make each value a list first (a case of what it may be) and flatten that"),
                     ('flatten_shallow', 'List.flatten([[[1]], [2]])', "m.alc:3:29: List.flatten of a list of values of several types, whose values may be lists: Elixir's takes the values out of those lists too, which Alchem's does not; make each value a list first (a case of what it may be) and flatten that"),
                     ('flatten_nil', 'List.flatten([nil, [1]])', "m.alc:3:29: List.flatten of lists that hold nil beside lists, list[option[list[integer]]]: Elixir's keeps each nil and takes the values out of the lists beside it, which Alchem's does not; write [] where nil stands"),
                     ('flatten_tail', 'List.flatten([[1]], [[2]])', 'm.alc:3:37: expected integer, found list[integer]: List.flatten puts its tail after the values as it is, so the tail is a list of those values'),
                     ('zip_stream', 'List.zip(Stream.map([[1]], fn d -> d end))', 'argument type mismatch for List.zip: expected list[list[a]], found stream[list[integer]]: Enum.to_list makes a list of it'),
                     ('zip_ranges', 'List.zip([1..2, 3..4])', 'argument type mismatch for List.zip: expected list[a], found Range: Enum.to_list makes a list of it'),
                     ('delete_range_hint', 'List.delete(1..3, 2)', 'm.alc:3:29: argument type mismatch for List.delete: expected list[a], found Range: Enum.to_list makes a list of it')]
            for name, call, said in cases:
                _, done = program('refused-' + name, f'defmodule M do\n  def main() do\n    IO.inspect({call})\n  end\nend\n', ['check'], None)
                assert done.returncode != 0 and said in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            # Nor are values of a union that may be lists, which Elixir's
            # flatten takes the values out of too.
            _, done = program('refused-flatten_union', 'defmodule M do\n  @type t :: integer | list(integer)\n  @spec f() :: [t]\n  def f(), do: [1, [2, 3]]\n  def main() do\n    IO.inspect(List.flatten(f()))\n  end\nend\n', ['check'], None)
            said = "m.alc:6:29: List.flatten of list[M.t], whose values may be lists: Elixir's takes the values out of those lists too, which Alchem's does not; make each value a list first (a case of what it may be) and flatten that"
            assert done.returncode != 0 and said in done.stdout + done.stderr, ('flatten_union', done.stdout, done.stderr)
            # Nor is a function that flattens lists of a variable given lists
            # for it, directly, by a generic caller or by reference: Elixir's
            # flatten takes those values out too, which its type does not
            # say. Written with every level, or given no lists, it runs.
            flat = 'defmodule M do\n  def flat(xs: list[list[a]]): list[a] do\n    List.flatten(xs)\n  end\n  def again(ys: list[list[b]]): list[b] do\n    flat(ys)\n  end\n  def main() do\n    CALL\n  end\nend\n'
            said = ": Elixir's List.flatten takes the values out of those lists too, which flat's type does not say; write in its type every level of lists it is given (list[list[list[a]]] for lists of lists of lists)"
            cases = [('flatten_generic', 'IO.inspect(flat([[[1]], [[2]]]))', 'm.alc:9:16: flat flattens lists of a, and a is list[integer] here' + said),
                     ('flatten_generic_caller', 'IO.inspect(again([[[1]], [[2]]]))', 'm.alc:9:16: again flattens lists of b, and b is list[integer] here' + said.replace("flat's", "again's").replace('list[a]]]', 'list[b]]]')),
                     ('flatten_generic_reference', 'g: fn[list[list[list[integer]]], list[list[integer]]] = &flat/1', 'm.alc:9:61: flat flattens lists of a, and a is list[integer] here' + said)]
            for name, call, said in cases:
                _, done = program('refused-' + name, flat.replace('CALL', call), ['check'], None)
                assert done.returncode != 0 and said in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            # Nor one without types given lists nested to two depths: of as
            # many levels as both have, list[list[a1]], so said the same way.
            untyped = 'defmodule M do\n  def flat(xs), do: List.flatten(xs)\n\n  def main() do\n    IO.inspect(flat([[1], [2]]))\n    IO.inspect(flat([[[1]], [[2]]]))\n  end\nend\n'
            _, done = program('refused-flatten_untyped_depths', untyped, ['check'], None)
            said_untyped = "m.alc:6:16: flat flattens lists of a1, and a1 is list[integer] here: Elixir's List.flatten takes the values out of those lists too, which flat's type does not say; write in its type every level of lists it is given (list[list[list[a1]]] for lists of lists of lists)"
            assert done.returncode != 0 and said_untyped in done.stdout + done.stderr, ('flatten_untyped_depths', done.stdout, done.stderr)
            _, done = program('flatten_generic_flat', flat.replace('CALL', 'IO.inspect({flat([[1], [2, 3]]), again([[:a], []])})'), ['run'], None)
            assert done.returncode == 0 and done.stdout == '{[1, 2, 3], [:a]}\n', ('flatten_generic_flat', done.stdout, done.stderr)

        def refused_atom_names():
            # A name beyond ASCII Elixir does not read, of two scripts or of
            # a character Unicode allows in no name, is refused with its
            # place, as an atom and as a key, and what to write instead;
            # alchem fmt writes atoms and keys as mix format does (é: and
            # +: bare, <|> between quote marks), and so reads them back.
            said = ': Elixir reads a name beyond ASCII only of the letters and marks Unicode allows in names, of one script, or each run between two _ of one; write it between quote marks, '
            cases = [('atom_scripts', 'IO.inspect(:a\u0431)', 'm.alc:3:16: unsupported syntax: invalid atom :a\u0431' + said + ':"a\u0431"'),
                     ('key_scripts', 'IO.inspect([a\u0431: 1])', 'm.alc:3:17: unsupported syntax: invalid key a\u0431' + said + '"a\u0431":'),
                     ('atom_subscript', 'IO.inspect(:x\u2081)', 'm.alc:3:16: unsupported syntax: invalid atom :x\u2081' + said + ':"x\u2081"')]
            # So is a variable's or a function's name, which starts with no
            # capital letter, and an alias, of ASCII alone, as Elixir's.
            named = ': Elixir reads a name beyond ASCII only of the letters and marks Unicode allows in names, of one script, or each run between two _ of one'
            cases += [('name_scripts', 'a\u0431 = 1', 'm.alc:3:5: unsupported syntax: invalid name a\u0431' + named),
                      ('name_subscript', 'IO.inspect(x\u2081)', 'm.alc:3:16: unsupported syntax: invalid name x\u2081' + named),
                      ('name_capital', '\u00c9a = 1', "m.alc:3:5: unsupported syntax: invalid name \u00c9a: a variable's or a function's name starts with no capital letter, as Elixir's does"),
                      ('name_alias', 'IO.inspect(M\u00f3d.f())', "m.alc:3:16: unsupported syntax: invalid alias M\u00f3d: an alias is of ASCII letters, digits and _ alone, as Elixir's is")]
            for name, call, text in cases:
                _, done = program('refused-' + name, f'defmodule M do\n  def main() do\n    {call}\n  end\nend\n', ['check'], None)
                assert done.returncode != 0 and text in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            written = 'defmodule M do\n  def main() do\n    IO.inspect({:\u00e9, :a@b, :<<>>, :"<|>", [\u00e9: 1, +: 2, a@b: 3, <<>>: 4, "::": 5, \u00e9?: 6]})\n  end\nend\n'
            for name, source in (('kept_atoms', written), ('kept_atoms_quoted', written.replace(':\u00e9,', ':"\u00e9",').replace(':<<>>,', ':"<<>>",').replace('+: 2', '"+": 2'))):
                work, done = program(name, source, ['fmt'], None)
                assert done.returncode == 0 and (work / 'm.alc').read_text() == written, (name, done, (work / 'm.alc').read_text())
            # A capture or a reference called where it stands keeps its
            # brackets: &(&1 + 1).(1) would capture what the call gives.
            called = 'defmodule M do\n  def main() do\n    IO.inspect((&(&1 + 1)).(1))\n    IO.inspect((&String.upcase/1).("x"))\n  end\nend\n'
            work, done = program('kept_called', called, ['fmt'], None)
            assert done.returncode == 0 and (work / 'm.alc').read_text() == called, (done, (work / 'm.alc').read_text())
            _, done = program('atom_names', written, ['run'], None)
            assert (done.returncode, done.stdout, done.stderr) == (0, '{:\u00e9, :a@b, :<<>>, :"<|>", [\u00e9: 1, +: 2, a@b: 3, <<>>: 4, "::": 5, \u00e9?: 6]}\n', ''), done

        def kept_nil():
            # A value that may be nil given where Elixir keeps nil as a
            # value of its own, which the type here does not hold (a map of
            # plain values, a list's tail, a list written with it where
            # plain values are taken): the program compiles, as it did, and
            # gives what Elixir gives where the value is there; where it is
            # nil it fails with one text, which docs/elixir-parity.md gives.
            # (Where Elixir raises for nil, or looks for nil as a key or a
            # member, the program does the same: the Elixir programs nil_*.)
            kept = 'nil where a value is taken: Elixir\'s result for nil here has no plain type'
            cases = [('put', 'Map.put(%{"x" => 1}, "k", Enum.at(l, at))', '%{"k" => 1, "x" => 1}'),
                     ('tail', '[0 | Enum.at([l], at)]', '[0, 1, 2]'),
                     ('joined', '[0] ++ Enum.at([l], at)', '[0, 1, 2]'),
                     ('listed', 'List.to_string([Enum.at([97], at)])', '"a"'),
                     ('option', 'String.split("a  b", " ", trim: Enum.at([true], at))', '["a", "b"]')]
            body = '  def at(n: integer): integer do\n    n\n  end\n  def main() do\n    l = [1, 2]\n'
            for name, text, _ in cases:
                for at in ('at(0)', 'at(5)'):
                    body += '    try do\n      IO.inspect(' + text.replace('at)', at + ')') + ')\n    rescue\n      e -> IO.inspect({e.__struct__, Exception.message(e)})\n    end\n'
            wanted = ''.join(there + '\n{RuntimeError,\n "' + kept.replace("\\'", "'") + '"}\n' for _, _, there in cases)
            _, done = program('kept-nil', 'defmodule M do\n' + body + '  end\nend\n', ['run'], None)
            assert (done.returncode, done.stdout, done.stderr) == (0, wanted, ''), done
            # Refused where they stand, with what to write: an operator
            # given a name that is always nil, which Elixir compiles and
            # fails on when it runs; and File.stat asked for time: :posix,
            # whose times are of another type than a File.Stat's here.
            refused = [('always', '    x = nil\n    IO.inspect(x + 1)\n', 'm.alc:4:16: x is always nil here, and nil + a value raises ArithmeticError in Elixir: give it a value, or leave the operation out where it is nil (case x do nil -> ...; v -> ... end)'),
                       ('ordered', '    x = nil\n    IO.inspect(x > 1)\n', 'm.alc:4:16: x is always nil here, and nil compared with > is ordered as the atom it is in Elixir, above every number and below every string, list and tuple: write the result, or compare a value'),
                       ('posix_stat', '    IO.inspect(File.stat!("m.alc", time: :posix).size)\n', 'm.alc:3:16: time: :posix gives a File.Stat whose times are integers, where a struct\'s field is of one type')]
            for name, text, said in refused:
                _, done = program('refused-nil-' + name, 'defmodule M do\n  def main() do\n' + text + '  end\nend\n', ['check'], None)
                assert done.returncode != 0 and said in done.stdout + done.stderr, (name, done.stdout, done.stderr)

        def refused_big():
            # A BigInt where it is not taken: refused with its place and
            # what to write. An integer is 64 bits, so a BigInt is none
            # where an index, a count or a power is asked; it meets a
            # BigInt or an integer in an operator, never a float; / gives
            # a float in Elixir; it is no key of a map or member of a set
            # yet; and an integer written past 64 bits is one only where
            # no integer is expected, and is no pattern.
            head = 'defmodule M do\n  def big(n: integer): BigInt do n end\n  def main() do\n    a = big(5)\n'
            fits = ': an integer is 64 bits, and BigInt.to_integer gives the one a BigInt is, where it fits them'
            cases = [('big_index', '    IO.inspect(Enum.at([1, 2, 3], a))\n', 'm.alc:5:35: expected integer, found BigInt' + fits),
                     ('big_count', '    IO.inspect(String.duplicate("x", a))\n', 'm.alc:5:38: expected integer, found BigInt' + fits),
                     ('big_bound', '    x: integer = a\n    IO.inspect(x)\n', 'm.alc:5:18: expected integer, found BigInt' + fits),
                     ('big_float', '    IO.inspect(a + 1.5)\n', 'm.alc:5:18: + of a BigInt takes a BigInt or an integer on its other side, found float'),
                     ('big_float_left', '    IO.inspect(2.0 * a)\n', 'm.alc:5:20: * of a BigInt takes a BigInt or an integer on its other side, found float'),
                     ('big_compared', '    IO.inspect(a < "5")\n', 'm.alc:5:18: < of a BigInt takes a BigInt or an integer on its other side, found string'),
                     ('big_divided', '    IO.inspect(a / 2)\n', "m.alc:5:18: / of a BigInt: Elixir's / gives a float, which holds few numbers past 64 bits as they are; write div(a, b) for the quotient"),
                     ('big_power', '    IO.inspect(2 ** a)\n', 'm.alc:5:21: the power of ** is an integer, found BigInt: BigInt.to_integer gives the integer a BigInt is'),
                     ('big_literal', '    x: integer = 100000000000000000000\n    IO.inspect(x + a)\n', 'm.alc:5:18: integer outside signed 64-bit range: an integer is 64 bits; give the value the type BigInt')]
            for name, body, text in cases:
                _, done = program('refused-' + name, head + body + '  end\nend\n', ['check'], None)
                assert done.returncode != 0 and text in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            # A module of a program may not take the library's name.
            _, done = program('refused-big_module', 'defmodule BigInt do\n  def main() do\n    IO.puts("mine")\n  end\nend\n', ['check'], None)
            assert done.returncode != 0 and 'reserved module name BigInt' in done.stdout + done.stderr, (done.stdout, done.stderr)

        def refused_indexed():
            # A list is not indexed with [ ], as Elixir's Access indexes
            # none (ArgumentError when run): refused with its place and
            # Enum.at to write. elem of a list is refused too (Elixir's
            # raises ArgumentError, "not a tuple"). A keyword list's atom
            # keys and a map's keys are still read with [ ]: the Elixir
            # program access_forms.
            said = 'a list is not indexed with [ ], as Elixir\'s Access indexes no list: write Enum.at(list, index)'
            cases = [('index_literal', '    IO.inspect([1, 2, 3][0])\n', f'm.alc:3:25: {said}'),
                     ('index_name', '    xs = [10, 20]\n    i = 1\n    IO.inspect(xs[i])\n', f'm.alc:5:18: {said}'),
                     ('index_sum', '    xs = [10, 20]\n    i = 0\n    IO.inspect(xs[i + 1])\n', f'm.alc:5:18: {said}'),
                     ('index_called', '    f: fn[integer, integer] = fn x -> x + 1 end\n    IO.inspect([f][0].(3))\n', f'm.alc:4:19: {said}'),
                     ('index_field', '    l = [%{run: 1}]\n    IO.inspect(l[0].run)\n', f'm.alc:4:17: {said}'),
                     ('index_nested', '    nested = [[1, 2], [3]]\n    IO.inspect(nested[1][0])\n', f'm.alc:4:22: {said}'),
                     ('elem_list', '    IO.inspect(elem([1, 2], 0))\n', 'm.alc:3:16: elem needs a tuple, found list[integer]')]
            for name, body, text in cases:
                _, done = program('refused-' + name, 'defmodule M do\n  def main() do\n' + body + '  end\nend\n', ['check'], None)
                assert done.returncode != 0 and text in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            # In a guard, and in a module of tests.
            guarded = 'defmodule M do\n  def f(xs) when xs[0] == 1, do: :one\n  def f(_), do: :other\n  def main() do\n    IO.inspect(f([1]))\n  end\nend\n'
            tested = 'defmodule MTest do\n  test "first" do\n    xs = [1]\n    assert xs[0] == 1\n  end\nend\n'
            for name, source, text in (('index_guard', guarded, 'm.alc:2:20: ' + said), ('index_test', tested, 'm.alc:4:14: ' + said)):
                _, done = program('refused-' + name, source, ['check'], None)
                assert done.returncode != 0 and text in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            # Nor is a tuple (Elixir's Access indexes no tuple: UndefinedFunctionError
            # when run): refused with its place and elem to write. elem of a
            # tuple is as it was.
            tupled = 'a tuple is not indexed with [ ], as Elixir\'s Access indexes no tuple: write elem(tuple, index)'
            cases = [('tuple_literal', '    IO.inspect({1, 2}[0])\n', f'm.alc:3:22: {tupled}'),
                     ('tuple_name', '    t = {:ok, 5}\n    IO.inspect(t[1])\n', f'm.alc:4:17: {tupled}'),
                     ('tuple_field', '    t = {%{run: 1}}\n    IO.inspect(t[0].run)\n', f'm.alc:4:17: {tupled}')]
            for name, body, text in cases:
                _, done = program('refused-' + name, 'defmodule M do\n  def main() do\n' + body + '  end\nend\n', ['check'], None)
                assert done.returncode != 0 and text in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            # Nor is a struct (Elixir's Access takes none: UndefinedFunctionError
            # when run): refused with its place and its field to read. A map
            # written there, or what a call gives, is read with [ ] as a
            # name's is: the Elixir program access_missing.
            structed = 'a struct is not indexed with [ ], as Elixir\'s Access takes no struct: read its field, s.name, or Map.get(s, key)'
            holder = 'defmodule Holder do\n  defstruct x: 1, y: "a"\nend\n\ndefmodule M do\n  def made(), do: %Holder{}\n  def main() do\n'
            cases = [('struct_name', '    s = %Holder{}\n    IO.inspect(s[:x])\n', f'm.alc:9:17: {structed}'),
                     ('struct_called', '    IO.inspect(made()[:y])\n', f'm.alc:8:22: {structed}'),
                     ('struct_missing', '    s = %Holder{}\n    IO.inspect(s[:zz])\n', f'm.alc:9:17: {structed}')]
            for name, body, text in cases:
                _, done = program('refused-' + name, holder + body + '  end\nend\n', ['check'], None)
                assert done.returncode != 0 and text in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            # Map's functions that give a record (a map whose values are of
            # several types) or a struct other keys, or a list of its values,
            # give what Alchem has no one type for: refused with their place
            # and what to write (write a type). So is the function given to
            # Map.update! of a key a record has not, which is never called,
            # where it fits none of the record's fields (written with its
            # types, it is taken: Elixir's KeyError). Those that keep the
            # keys are the Elixir program record_struct_maps, and
            # update_missing_key the KeyError of a function that fits.
            reshaped = ', which Alchem gives no one type: read or replace the keys it has, m.key or %{m | key: value}, or write the map with values of one type'
            several = 'a map whose values are of several types, %{a: integer, b: string}, gives '
            spot = 'a struct, %{x: integer, y: string}, gives '
            cases = [('record_delete', '    r = %{a: 1, b: "s"}\n    IO.inspect(Map.delete(r, :a))\n', f'm.alc:9:16: Map.delete of {several}a map of other keys{reshaped}'),
                     ('record_put_new_key', '    r = %{a: 1, b: "s"}\n    IO.inspect(Map.put(r, :c, 2))\n', f'm.alc:9:16: Map.put of {several}a map of other keys{reshaped}'),
                     ('record_values', '    r = %{a: 1, b: "s"}\n    IO.inspect(Map.values(r))\n', f'm.alc:9:16: Map.values of {several}a list of values of several types{reshaped}'),
                     ('record_merge', '    r = %{a: 1, b: "s"}\n    IO.inspect(Map.merge(r, %{a: 5}))\n', f'm.alc:9:16: Map.merge of {several}a map of other keys{reshaped}'),
                     ('record_update_unfitted', '    r = %{a: 1, b: "s"}\n    IO.inspect(Map.update!(r, :c, fn v -> v * 2.5 end))\n', 'm.alc:9:35: cannot infer the parameter types of this function here; write fn(name: type): type do ... end'),
                     ('struct_to_list', '    s = %Holder{}\n    IO.inspect(Map.to_list(s))\n', f'm.alc:9:16: Map.to_list of {spot}a list of values of several types{reshaped}'),
                     ('struct_put_key', '    s = %Holder{}\n    IO.inspect(Map.put(s, :z, 1))\n', f'm.alc:9:16: Map.put of {spot}a map of other keys{reshaped}')]
            for name, body, text in cases:
                _, done = program('refused-' + name, holder + body + '  end\nend\n', ['check'], None)
                assert done.returncode != 0 and text in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            _, done = program('record-update-typed', holder + '    r = %{a: 1, b: "s"}\n    IO.inspect(Map.update!(r, :c, fn(v: float): float do v * 2.5 end))\n  end\nend\n', ['run'], None)
            assert done.returncode == 1 and 'key :c not found in:\n\n    %{a: 1, b: "s"}\n' in done.stderr, ('record-update-typed', done.stdout, done.stderr)
            _, done = program('elem-tuple', 'defmodule M do\n  def main() do\n    t = {:ok, 5}\n    IO.inspect(elem(t, 1))\n    IO.inspect(put_elem(t, 0, :error))\n  end\nend\n', ['run'], None)
            assert (done.returncode, done.stdout) == (0, '5\n{:error, 5}\n'), ('elem-tuple', done.stdout, done.stderr)
            # A function a field holds is called with a dot, v.run.(3), as
            # Elixir's: v.run(3) calls a function run of the module v names,
            # and of a map Elixir raises ArgumentError (add a dot). Refused
            # with its place; the dotted call is as it was.
            dotted = 'a function a field holds is called with a dot, as Elixir calls it: v.run.(x), where v.run(x) calls a function of a module'
            head = 'defmodule Op do\n  defstruct run: nil\nend\n\ndefmodule M do\n  def main() do\n'
            cases = [('field_map', '    v = %{run: fn x -> x + 1 end}\n    IO.inspect(v.run(3))\n', f'm.alc:8:16: {dotted}')]
            for name, body, text in cases:
                _, done = program('refused-' + name, head + body + '  end\nend\n', ['check'], None)
                assert done.returncode != 0 and text in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            typed = 'defmodule M do\n  struct Op do\n    run: fn[integer, integer]\n  end\n  def mk(): Op do %Op{run: fn x -> x + 1 end} end\n  def main() do\n    v = mk()\n    IO.inspect(v.run(3))\n  end\nend\n'
            _, done = program('refused-field_struct', typed, ['check'], None)
            assert done.returncode != 0 and f'm.alc:8:16: {dotted}' in done.stdout + done.stderr, ('field_struct', done.stdout, done.stderr)
            _, done = program('field-dotted', 'defmodule M do\n  def main() do\n    v = %{run: fn x -> x + 1 end}\n    IO.inspect(v.run.(3))\n  end\nend\n', ['run'], None)
            assert (done.returncode, done.stdout) == (0, '4\n'), ('field-dotted', done.stdout, done.stderr)

        def refused_shared():
            # What an agent or a registry holds is found by its name, whoever
            # asks: of one type, never of the type each call gives. One
            # started in two places with states of two types is told by the
            # function that reads it.
            told = 'found the type each call gives; write the type of the parameter it is given, name: type'
            held = 'defmodule M do\n  def start(name, v), do: Agent.start_link(fn -> v end, name: name)\n  def main() do\n    start(:a, 1)\n    start(:b, "x")\n'
            cases = [('shared_agent', held + '  end\nend\n', f'm.alc:2:27: Agent.start_link: what an agent with a name holds is of one type, {told}'),
                     ('shared_meta', 'defmodule M do\n  def note(k, v), do: Registry.put_meta(R, k, v)\n  def main() do\n    Registry.start_link(keys: :unique, name: R)\n    note(:a, 1)\n    note(:b, "x")\n  end\nend\n', f'm.alc:2:23: Registry.put_meta: what a registry holds is of one type, {told}'),
                     ('shared_two', 'defmodule M do\n  def one(), do: Agent.start_link(fn -> 1 end, name: :t)\n  def two(), do: Agent.start_link(fn -> "x" end, name: :t)\n  def main() do\n    one()\n    two()\n    IO.inspect(Agent.get(:t, fn s -> s end))\n  end\nend\n', 'm.alc:7:30: cannot infer the type of parameter 1 of this function; write fn(name: type): type do ... end')]
            for name, body, text in cases:
                _, done = program('refused-' + name, body, ['check'], None)
                assert done.returncode != 0 and text in done.stdout + done.stderr, (name, done.stdout, done.stderr)

        def refused_builtins():
            # The first language's bare built-ins are no functions of Elixir
            # (undefined function when compiled): each is refused where it
            # is called, with Elixir's function to write. A module's own
            # function of the name, an imported one and a variable of the
            # name are as they were.
            cases = [('get', '    IO.inspect(get(%{7 => 1}, 100, 2))\n', 'm.alc:3:16: get/3 is no function of Elixir: write Map.get(map, key, default)'),
                     ('put', '    IO.inspect(put(%{}, :a, 1))\n', 'm.alc:3:16: put/3 is no function of Elixir: write Map.put(map, key, value)'),
                     ('has_key', '    IO.inspect(has_key(%{a: 1}, :a))\n', 'm.alc:3:16: has_key/2 is no function of Elixir: write Map.has_key?(map, key)'),
                     ('map', '    IO.inspect(map([1, 2], fn(x: integer): integer do x + 1 end))\n', 'm.alc:3:16: map/2 is no function of Elixir: write Enum.map(enumerable, fun)'),
                     ('filter', '    IO.inspect(filter([1, 2], fn(x: integer): boolean do x > 1 end))\n', 'm.alc:3:16: filter/2 is no function of Elixir: write Enum.filter(enumerable, fun)'),
                     ('reduce', '    IO.inspect(reduce([1, 2], 0, fn(a: integer, x: integer): integer do a + x end))\n', 'm.alc:3:16: reduce/3 is no function of Elixir: write Enum.reduce(enumerable, acc, fn element, acc -> ... end), whose function takes the element first'),
                     ('prepend', '    IO.inspect(prepend([2], 1))\n', 'm.alc:3:16: prepend/2 is no function of Elixir: write [value | list]'),
                     ('concat', '    IO.inspect(concat([1], [2]))\n', 'm.alc:3:16: concat/2 is no function of Elixir: write Enum.concat(left, right) or left ++ right'),
                     ('piped', '    [1, 2] |> map(fn(x: integer): integer do x end) |> IO.inspect()\n', 'm.alc:3:15: map/2 is no function of Elixir: write Enum.map(enumerable, fun)')]
            for name, body, text in cases:
                _, done = program('refused-builtin-' + name, 'defmodule M do\n  def main() do\n' + body + '  end\nend\n', ['check'], None)
                assert done.returncode != 0 and text in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            own = 'defmodule M do\n  def get(m, k, d), do: {:own, Map.get(m, k, d)}\n  def map(x), do: x * 2\n  def main() do\n    IO.inspect(get(%{1 => 2}, 1, 0))\n    IO.inspect(map(21))\n    map = %{a: 1}\n    IO.inspect(map)\n  end\nend\n'
            _, done = program('builtin-own', own, ['run'], None)
            assert (done.returncode, done.stdout) == (0, '{:own, 2}\n42\n%{a: 1}\n'), ('builtin-own', done.stdout, done.stderr)
            imported = 'defmodule M do\n  import Enum, only: [map: 2, filter: 2, reduce: 3]\n  def main() do\n    IO.inspect(map([1, 2], fn x -> x * 2 end))\n    IO.inspect(filter([1, 2, 3], fn x -> x > 1 end))\n    IO.inspect(reduce([1, 2, 3], 0, fn x, acc -> x + acc end))\n  end\nend\n'
            _, done = program('builtin-imported', imported, ['run'], None)
            assert (done.returncode, done.stdout) == (0, '[2, 4]\n[2, 3]\n6\n'), ('builtin-imported', done.stdout, done.stderr)

        def refused_raised():
            # A bare rescue arm's name is the exception (Kernel.Raised) where
            # the arm gives it out; where the try's body gives a value of
            # another type, which Elixir's try gives here and the exception
            # there, it is refused where the arm gives it (docs/elixir-parity.md
            # says what to write). It gave the failure's message.
            cases = [('raised_value', '    x = try do String.to_integer("zz") rescue e -> e end\n    IO.inspect(x)\n', 'm.alc:3:52: expected integer, found exception'),
                     ('raised_tagged', '    x = try do String.to_integer("zz") rescue e -> {:error, e} end\n    IO.inspect(x)\n', 'm.alc:3:52: expected integer, found tuple[atom,exception]'),
                     ('raised_text', '    x = try do "fine" rescue e -> e end\n    IO.inspect(x)\n', 'm.alc:3:35: expected string, found exception'),
                     # Without a pattern narrowing the exception, the arm
                     # can receive a failure with no key. The narrowed
                     # form runs in tests/elixir/rescue_pattern.
                     ('raised_mixed', '    try do\n      IO.inspect(Map.fetch!(%{a: 2}, :b))\n      IO.inspect(Map.fetch!(%{"hi" => 4}, "other"))\n    rescue\n      e in KeyError -> IO.inspect(e.key)\n    end\n', 'm.alc:7:35: cannot infer one type for rescued field key'),
                     ('raised_field', '    r = try do {:ok, Map.fetch!(%{a: 1}, :c)} rescue e -> {:error, e} end\n    case r do\n      {:error, e} -> IO.inspect(e.key)\n      {:ok, _} -> :ok\n    end\n', 'm.alc:5:33: an exception given out of its rescue arm holds its kind and message, not key; a field of the program\'s own exception is read where an arm takes it by its kind, rescue e in Kind -> e.key'),
                     ('raised_kind', '    r = try do {:ok, Map.fetch!(%{a: 1}, :c)} rescue e -> {:error, e} end\n    case r do\n      {:error, e} -> IO.inspect(e.kind)\n      {:ok, _} -> :ok\n    end\n', 'm.alc:5:33: an exception given out of its rescue arm holds its kind and message, not kind'),
                     # A field of Elixir's exception that is told from the
                     # failure's kind and message is read
                     # (tests/elixir/raised_fields); one that is a value
                     # of the program's or is not in the message, and one
                     # another kind's exception has, is refused where it
                     # is read, as is one whose type differs from kind to
                     # kind in an arm that takes any.
                     ('field_other_kind', '    IO.inspect(try do\n      File.read!("/nonexistent/zz")\n    rescue\n      e in File.Error -> e.source\n    end)\n', "m.alc:6:26: a failure carries its kind and its message, and the field source of Elixir's exception is not told from them"),
                     ('field_data', '    IO.inspect(try do\n      JSON.decode!("[1, x]")\n      ""\n    rescue\n      e in JSON.DecodeError -> e.data\n    end)\n', "m.alc:7:32: a failure carries its kind and its message, and the field data of Elixir's exception is not told from them"),
                     ('field_enumerable', '    IO.inspect(try do\n      Enum.fetch!([1, 2], 5)\n    rescue\n      e in Enum.OutOfBoundsError -> length(e.enumerable)\n    end)\n', "m.alc:6:44: a failure carries its kind and its message, and the field enumerable of Elixir's exception is not told from them"),
                     ('field_action_bare', '    IO.inspect(try do\n      File.read!("/nonexistent/zz")\n    rescue\n      e -> e.action\n    end)\n', "m.alc:6:12: the field action is of another type in each of Elixir's exceptions that have it")]
            for name, body, text in cases:
                _, done = program('refused-' + name, 'defmodule M do\n  def main() do\n' + body + '  end\nend\n', ['check'], None)
                assert done.returncode != 0 and text in done.stdout + done.stderr, (name, done.stdout, done.stderr)

            # IO.inspect returns the printed value. A caller that reads
            # report's result needs one type across its branches.
            report = (ROOT / 'tests/elixir/rescue_returned.alc').read_text()
            used = report.replace('    report(0)', '    IO.inspect(report(0))')
            _, done = program('refused-report-result', used, ['check'], None)
            row, line = next((i, line) for i, line in enumerate(used.splitlines(), 1) if '{key, term}' in line)
            place = f"m.alc:{row}:{line.index('{key, term}') + 1}: "
            assert done.returncode != 0 and place + 'expected integer, found tuple' in done.stdout + done.stderr, (done.stdout, done.stderr)

        def refused_fetch_apart():
            # A fetch's {:ok, value} or :error compared with a value that
            # may be nil (==, !=, in, a pin, an argument a function takes as
            # it took another): one was made the other, so that
            # Map.fetch(m, "zz") == Enum.at(l, 5) was true (:error made
            # nil), where Elixir's is false. Those that are never equal are
            # false (tests/elixir/fetch_apart); where the value may be
            # :error or a tuple, or the two stand within tuples or lists,
            # the comparison is refused where it stands. == of a fetch's
            # or a parse's result, or a result, and an atom or a tuple,
            # written there or held by a name, on either side, has one
            # answer (tests/elixir/shapes_compared); it is refused only
            # where the types leave the answer open.
            said = " of {:ok, value} or :error, what a fetch gives, and a value that may be nil: Elixir keeps the two apart (nil is not :error, and a value is not {:ok, value}); compare the fetch's result with {:ok, value} or :error, or take it apart with case"
            both = 'x = Map.fetch(%{"a" => 1}, "zz")\n    y = Enum.at([1], 5)\n    '
            cases = [('apart_within', both + 'IO.inspect({x, 1} == {y, 1})', 'm.alc:5:23: ==' + said),
                     ('apart_atoms', 'IO.inspect(Map.fetch(%{"a" => :x}, "zz") != Enum.at([:error], 0))', 'm.alc:3:46: !=' + said),
                     ('apart_listed', both + 'IO.inspect([x] == [y])', 'm.alc:5:20: ==' + said),
                     ('apart_in', 'x = Enum.at([:error], 0)\n    y = Map.fetch(%{a: 1}, :b)\n    IO.inspect(x in [y])', 'm.alc:5:18: in' + said),
                     ('apart_member', both + 'IO.inspect(Enum.member?([y], x))', 'm.alc:5:34: an argument of Enum.member?' + said),
                     ('apart_member_call', 'IO.inspect(Enum.member?([Enum.at([1], 5)], Map.fetch(%{"a" => 1}, "zz")))', 'm.alc:3:48: an argument of Enum.member?' + said),
                     ('apart_deleted', both + 'IO.inspect(List.delete([x], y))', 'm.alc:5:33: an argument of List.delete' + said),
                     ('apart_pinned', both + 'IO.inspect(case x do\n      ^y -> 1\n      _ -> 2\n    end)', 'm.alc:6:7: pinned binding "y" has type option[integer], pattern requires ({:ok, integer} | :error)'),
                     # (An atom or a tuple a name holds and a fetch's, a
                     # parse's or a file function's result have one answer,
                     # which tests/elixir/shapes_compared holds to Elixir's;
                     # not where the types leave it open: a number here an
                     # integer and there a float, a list that may be empty.)
                     ('apart_numbers', 'x = {:ok, 1}\n    y = Map.fetch(%{a: 1.0}, :a)\n    IO.inspect(x == y)', 'm.alc:5:21: expected tuple[atom,integer], found ({:ok, float} | :error)'),
                     ('apart_lists', 'x = {:ok, []}\n    y = File.rm_rf("/nonexistent/zz")\n    IO.inspect(x == y)', 'm.alc:5:21: expected tuple[atom,list[integer]], found Binary.file_tree'),
                     ('apart_nested_boolean', 'x = {true, 1}\n    y = {:true, 1}\n    IO.inspect(y == x)', 'm.alc:5:21: expected tuple[atom,integer], found tuple[boolean,integer]')]
            for name, body, text in cases:
                _, done = program('refused-' + name, 'defmodule M do\n  def main() do\n    ' + body + '\n  end\nend\n', ['check'], None)
                assert done.returncode != 0 and text in done.stdout + done.stderr, (name, done.stdout, done.stderr)

        def refused_with_left():
            # A with without an else gives what its clause does not take as
            # it is. A fetch's :error was given as nil, and {:ok, 1} as 1;
            # of a value that may be nil, nil as :error. Where the value it
            # gives and what is left over are of no one type it is refused
            # (where they are, tests/elixir/with_left_over).
            left = ' that does not match its with clause cannot become the '
            add = ' this with produces; add an else'
            fetched = 'a ({:ok, integer} | :error)' + left
            of_fetch = ' is what a fetch gives, Map.fetch(map, key), and this value is one of type integer or nil: match the value itself, and nil'
            cases = [('left_list', 'l = with {:ok, l} <- Map.fetch(%{a: [1]}, :b), do: l\n    IO.inspect(l)', 'm.alc:3:26: a ({:ok, list[integer]} | :error)' + left + 'list[integer]' + add),
                     ('left_guard', 'v = with {:ok, v} when v > 1 <- Map.fetch(%{a: 1}, :a), do: v\n    IO.inspect(v)', 'm.alc:3:37: ' + fetched + 'integer' + add),
                     ('left_tagged', 'v = with {:ok, v} <- Map.fetch(%{a: 1}, :a), do: {:ok, v}\n    IO.inspect(v)', 'm.alc:3:26: ' + fetched + 'tuple[atom,integer]' + add),
                     ('left_maybe', 'v = with %{a: v} <- List.first([%{b: 1}]), do: v\n    IO.inspect(v)', 'm.alc:3:25: a option[map[atom,integer]]' + left + 'integer' + add),
                     ('left_read', 'v = with {:ok, _} <- File.read("/nope"), do: 1\n    IO.inspect(v)', left + 'integer' + add),
                     # (A case, a with, a function or a binding that takes a
                     # value that may be nil for a fetch's: {:ok, v} took 1,
                     # and :error took nil.)
                     ('get_ok', 'IO.inspect(case Map.get(%{a: 1}, :a) do\n      {:ok, v} -> v\n      _ -> 0\n    end)', 'm.alc:4:7: {:ok, value}' + of_fetch),
                     ('get_error', 'IO.inspect(case Enum.find([1, 2], fn x -> x > 2 end) do\n      :error -> 0\n      v -> v\n    end)', 'm.alc:4:7: :error' + of_fetch),
                     ('get_with', 'IO.inspect(with {:ok, v} <- Map.get(%{a: 1}, :a) do v else _ -> 0 end)', 'm.alc:3:21: {:ok, value}' + of_fetch),
                     ('get_else', 'IO.inspect(with 2 <- Map.get(%{a: 1}, :a) do 5 else :error -> 0; _ -> 1 end)', 'm.alc:3:57: :error' + of_fetch),
                     ('get_bound', '{:ok, v} = Map.get(%{a: 1}, :a)\n    IO.inspect(v)', 'm.alc:3:5: {:ok, value}' + of_fetch),
                     ('fetch_nil', 'IO.inspect(case Map.fetch(%{a: 1}, :a) do\n      nil -> 0\n      _ -> 1\n    end)', 'm.alc:4:7: pattern type does not match ({:ok, integer} | :error)')]
            for name, body, text in cases:
                _, done = program('refused-' + name, 'defmodule M do\n  def main() do\n    ' + body + '\n  end\nend\n', ['check'], None)
                assert done.returncode != 0 and text in done.stdout + done.stderr, (name, done.stdout, done.stderr)

        def refused_fetch_mixed():
            # An option (some/none: a value or nil in Elixir) beside a
            # fetch's {:ok, value} or :error in one list or one map's
            # values: one was made the other, none printed as :error and
            # some("y") as {:ok, "y"}, or {:ok, "x"} as "x". Each is
            # refused where it stands, with the shapes to write.
            said = 'an option, a value or nil in Elixir, beside {:ok, value} or :error, what a fetch gives, in one '
            cases = [('fetch_tail', 'IO.inspect([Path.safe_relative("x") | [none, some("y")]])', 'm.alc:3:44: ' + said + 'list'),
                     ('fetch_none', 'IO.inspect([Map.fetch(%{a: 1}, :a), none])', 'm.alc:3:41: ' + said + 'list'),
                     ('fetch_after', 'IO.inspect([some("y"), Path.safe_relative("x")])', 'm.alc:3:28: ' + said + 'list'),
                     ('fetch_valued', 'IO.inspect(%{:ok => Base.decode32("a"), :a => none})', 'm.alc:3:51: ' + said + "map's values"),
                     ('fetch_bound', 'r = Map.fetch(%{a: 1}, :a)\n    IO.inspect([r, some(2)])', 'm.alc:4:20: ' + said + 'list'),
                     # (The arms of one case or if: :error printed as nil.)
                     ('fetch_arms', 'x = case System.argv() do\n      [] -> some("x")\n      _ -> Base.decode64("!!")\n    end\n    IO.inspect(x)', 'm.alc:5:12: ' + said[:-len('in one ')] + 'in the arms of one if or case'),
                     ('fetch_if', 'y = if System.argv() == [], do: Map.fetch(%{a: 1}, :b), else: none\n    IO.inspect(y)', 'm.alc:3:37: ' + said[:-len('in one ')] + 'in the arms of one if or case'),
                     # (Where the option or the fetch is no arm's call
                     # itself but what an arm gives, a try's, a with's
                     # within an arm, a name's: :error printed as nil, and
                     # some(2) as {:ok, 2}.)
                     ('fetch_tried', 'x = case System.argv() do\n      [_] -> try do\n          some(false)\n        rescue\n          _ -> none\n        end\n      _ -> Keyword.fetch([a: true], :b)\n    end\n    IO.inspect(x)', 'm.alc:9:12: ' + said[:-len('in one ')] + 'in the arms of one if or case'),
                     ('fetch_within', 'IO.inspect(with [] <- System.argv() do\n        (with [] <- [] do\n          some("x")\n        else\n          _ -> none\n        end)\n      else\n        _ -> Keyword.fetch([a: "y"], :b)\n      end)', 'm.alc:10:14: ' + said[:-len('in one ')] + 'in the arms of one if or case'),
                     ('fetch_bound_within', 'IO.inspect(with [x] <- System.argv() do\n        (with "" <- x do\n          some(x)\n        else\n          _ -> none\n        end)\n      else\n        _ -> Keyword.fetch([a: "y"], :b)\n      end)', 'm.alc:10:14: ' + said[:-len('in one ')] + 'in the arms of one if or case'),
                     ('fetch_named', 'r = Map.fetch(%{a: 1}, :b)\n    IO.inspect(case System.argv() do\n      [] -> r\n      _ -> some(2)\n    end)', 'm.alc:5:13: ' + said[:-len('in one ')] + 'in the arms of one if or case'),
                     # (An option that is no call's nor a name's but what a
                     # case, an if, a cond or a try written there gives,
                     # all its arms none; one within a tuple or a list; what
                     # a try's body and its arm give; an argument a
                     # function takes as it took another, and what a
                     # function given gives beside what it is given: none
                     # was made :error, [{:ok, ""}, :error] for Elixir's
                     # [{:ok, ""}, nil], and a fetch's {:ok, 1} made 1.)
                     ('mixed_case_none', 'IO.inspect([Base.url_decode64(""), (case {10, true} do\n      {0, _} -> none\n      {_, _} -> none\n    end)])', 'm.alc:3:41: ' + said + 'list'),
                     ('mixed_rescued', 'IO.inspect(try do\n      raise "x"\n    rescue\n      _ -> [Base.hex_decode32("42"), Base.url_decode64(""), (if System.argv() == [] do none else none end)]\n    end)', 'm.alc:6:62: ' + said + 'list'),
                     ('mixed_if_none', 'x = Base.url_decode64("")\n    IO.inspect([x, (if System.argv() == [] do none else none end)])', 'm.alc:4:21: ' + said + 'list'),
                     ('mixed_try_none', 'IO.inspect([Base.url_decode64(""), (try do\n      none\n    rescue\n      _ -> none\n    end)])', 'm.alc:3:41: ' + said + 'list'),
                     ('mixed_cond_none', 'IO.inspect([Base.url_decode64(""), (cond do\n      System.argv() == [] -> none\n      true -> some("a")\n    end)])', 'm.alc:3:41: ' + said + 'list'),
                     ('mixed_valued', 'IO.inspect(%{a: Base.url_decode64(""), b: (case System.argv() do\n      [] -> none\n      _ -> none\n    end)})', 'm.alc:3:48: ' + said + "map's values"),
                     ('mixed_within_tuple', 'IO.inspect([{Base.url_decode64(""), 1}, {none, 1}])', 'm.alc:3:45: ' + said + 'list'),
                     ('mixed_within_list', 'IO.inspect([[Base.url_decode64("")], [(if System.argv() == [] do none else none end)]])', 'm.alc:3:42: ' + said + 'list'),
                     ('mixed_joined', 'IO.inspect([Map.fetch(%{a: 1}, :a)] ++ [(if System.argv() == [] do none else none end)])', 'm.alc:3:46: ' + said + 'list'),
                     ('mixed_try_arms', 'IO.inspect(try do\n      none\n    rescue\n      _ -> Base.url_decode64("")\n    end)', 'm.alc:6:12: ' + said[:-len('in one ')] + 'in the arms of one if or case'),
                     ('mixed_try_body', 'IO.inspect(try do\n      Base.url_decode64("")\n    rescue\n      _ -> Enum.at(["a"], 5)\n    end)', 'm.alc:4:7: ' + said[:-len('in one ')] + 'in the arms of one if or case'),
                     ('mixed_put', 'IO.inspect(Map.put(%{a: Map.fetch(%{a: 1}, :a)}, :b, none))', 'm.alc:3:58: ' + said[:-len('one ')] + 'the arguments of Map.put'),
                     ('mixed_inserted', 'IO.inspect(List.insert_at([Map.fetch(%{a: 1}, :a)], 0, none))', 'm.alc:3:60: ' + said[:-len('one ')] + 'the arguments of List.insert_at'),
                     ('mixed_default', 'IO.inspect(Enum.at([Map.fetch(%{a: 1}, :a)], 3, none))', 'm.alc:3:53: ' + said[:-len('one ')] + 'the arguments of Enum.at'),
                     ('mixed_got', 'IO.inspect(Map.get(%{a: Map.fetch(%{a: 1}, :a)}, :b, none))', 'm.alc:3:58: ' + said[:-len('one ')] + 'the arguments of Map.get'),
                     ('mixed_reduced', 'IO.inspect(Enum.reduce([1], Map.fetch(%{a: 1}, :a), fn _, _ -> none end))', 'm.alc:3:68: ' + said[:-len('one ')] + 'what a function given gives and what it is given'),
                     ('mixed_reduced_fetch', 'IO.inspect(Enum.reduce([1], Enum.at([1], 5), fn _, _ -> Map.fetch(%{a: 1}, :a) end))', 'm.alc:3:61: ' + said[:-len('one ')] + 'what a function given gives and what it is given'),
                     ('mixed_lambda', 'IO.inspect(Enum.map([1, 2], fn x -> if x > 1 do Base.url_decode64("") else none end end))', 'm.alc:3:53: ' + said[:-len('in one ')] + 'in the arms of one if or case')]
            for name, body, text in cases:
                _, done = program('refused-' + name, 'defmodule M do\n  def main() do\n    ' + body + '\n  end\nend\n', ['check'], None)
                assert done.returncode != 0 and text in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            # A calendar function's {:error, reason}, its reason an atom,
            # beside Alchem's own ok(value) or error(text) in the arms of
            # one if or case (or with): the reason was made its text,
            # "invalid date: \"a\"" for :invalid_format. Refused where the
            # calendar's result stands.
            told = "Elixir's {:error, reason} of a calendar function, the reason an atom, beside Alchem's own ok(value) or error(text), in the arms of one if or case: Elixir keeps the atom; write one shape for both, {:error, reason} with an atom, or error(text) with the reason's text (Atom.to_string(reason))"
            cases = [('calendar_after', 'IO.inspect(case System.argv() do\n      [_] -> error("none")\n      _ -> Date.from_iso8601("a")\n    end)', 'm.alc:5:12: ' + told),
                     ('calendar_named', 'd = Date.from_iso8601("a")\n    IO.inspect(case System.argv() do\n      [] -> d\n      _ -> error("none")\n    end)', 'm.alc:5:13: ' + told),
                     ('calendar_alias', 't = Time.from_iso8601("x")\n    other = t\n    IO.inspect(if System.argv() == [], do: other, else: ok(~T[12:00:00]))', 'm.alc:5:44: ' + told),
                     ('calendar_first', 'IO.inspect(case System.argv() do\n      [] -> Date.from_iso8601("a")\n      _ -> ok(~D[2024-01-01])\n    end)', 'm.alc:4:13: ' + told),
                     ('calendar_listed', 'IO.inspect(case System.argv() do\n      [] -> Date.from_iso8601("a")\n      _ -> List.first!([error("abc"), ok(~D[2024-02-29])])\n    end)', 'm.alc:4:13: ' + told),
                     ('calendar_if', 'x = if System.argv() == [], do: Time.from_iso8601("25:00:00"), else: error("no")\n    IO.inspect(x)', 'm.alc:3:37: ' + told),
                     ('calendar_through', 'IO.inspect(case System.argv() do\n      [] -> hd(Enum.map(["a"], fn s -> Date.from_iso8601(s) end))\n      _ -> error("x")\n    end)', 'm.alc:4:13: ' + told),
                     ('calendar_with', 'IO.inspect(with [] <- System.argv() do\n        NaiveDateTime.from_iso8601("x")\n      else\n        _ -> error("argument")\n      end)', 'm.alc:4:9: ' + told)]
            for name, body, text in cases:
                _, done = program('refused-' + name, 'defmodule M do\n  def main() do\n    ' + body + '\n  end\nend\n', ['check'], None)
                assert done.returncode != 0 and text in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            # Where the type is written, of a name, of a function's result
            # or of what an if or case is given to, each arm is made it (an
            # option given where a fetch's result is expected, or the
            # other way): no join, and taken.
            arms = 'case System.argv() do\n      [] -> Map.fetch(%{a: 1}, :a)\n      _ -> none\n    end'
            taken = [('fetch_declared', '  def main() do\n    x: option[integer] = ' + arms + '\n    IO.inspect(x)\n  end\n'),
                     ('calendar_named_declared', '  def main() do\n    d: result[Date, string] = Date.from_iso8601("a")\n    IO.inspect(if System.argv() == [], do: d, else: error("no"))\n  end\n'),
                     ('calendar_rebound', '  def main() do\n    d = Date.from_iso8601("a")\n    IO.inspect(d)\n    d: result[Date, string] = Date.from_iso8601("b")\n    IO.inspect(if System.argv() == [], do: d, else: error("no"))\n  end\n'),
                     ('calendar_named_join', '  def main() do\n    d = Date.from_iso8601("a")\n    x: result[Date, string] = if System.argv() == [], do: d, else: error("no")\n    IO.inspect(x)\n  end\n'),
                     ('fetch_result', '  def pick(): option[integer] do\n    ' + arms + '\n  end\n\n  def main() do\n    IO.inspect(pick())\n  end\n'),
                     ('fetch_given', '  def shown(x: option[integer]): string do\n    inspect(x)\n  end\n\n  def main() do\n    IO.puts(shown(' + arms + '))\n  end\n'),
                     ('calendar_declared', '  def main() do\n    d: result[Date, string] = if System.argv() == [], do: Date.from_iso8601("a"), else: error("no")\n    IO.inspect(d)\n  end\n')]
            for name, body in taken:
                _, done = program('taken-' + name, 'defmodule M do\n' + body + 'end\n', ['check'], None)
                assert done.returncode == 0, (name, done.stdout, done.stderr)

        def refused_unwritten():
            # JSON.encode! writes no tuple, range or set, alone or
            # within a list, a map's values or a value that may be
            # nil, as Elixir's writes none
            # (Protocol.UndefinedError): each is refused with the
            # list to write.
            cases = [('json_tuple', 'JSON.encode!({1, "x"})', "m.alc:3:16: JSON.encode! takes no tuple, found tuple[integer,string]: Elixir's raises Protocol.UndefinedError for one; write the list, Tuple.to_list(tuple)"),
                     ('json_tagged', 'JSON.encode!({:ok, 1})', "m.alc:3:16: JSON.encode! takes no tuple, found tuple[atom,integer]: Elixir's raises Protocol.UndefinedError for one; write the list, Tuple.to_list(tuple)"),
                     ('json_range', 'JSON.encode!(1..3)', "m.alc:3:16: JSON.encode! takes no range: Elixir's raises Protocol.UndefinedError for one; write the list, Enum.to_list(range)"),
                     ('json_set', 'JSON.encode!(MapSet.new([1]))', "m.alc:3:16: JSON.encode! takes no set, found set[integer]: Elixir's raises Protocol.UndefinedError for one; write the list, MapSet.to_list(set)"),
                     ('json_listed', 'JSON.encode!([{1, 2}])', "m.alc:3:16: JSON.encode! takes no tuple, found tuple[integer,integer]: Elixir's raises Protocol.UndefinedError for one; write the list, Tuple.to_list(tuple)"),
                     ('json_valued', 'JSON.encode!(%{a: 1..2})', "m.alc:3:16: JSON.encode! takes no range: Elixir's raises Protocol.UndefinedError for one; write the list, Enum.to_list(range)"),
                     ('json_held', 'JSON.encode!(Map.get(%{a: {1, 2}}, :a))', "m.alc:3:16: JSON.encode! takes no tuple, found tuple[integer,integer]: Elixir's raises Protocol.UndefinedError for one; write the list, Tuple.to_list(tuple)"),
                     ('json_keywords', 'JSON.encode!([a: 1])', "m.alc:3:16: JSON.encode! takes no keyword list, found list[tuple[atom,integer]]: Elixir's raises Protocol.UndefinedError for one; write the map, Map.new(list)"),
                     ('json_piped', '{1, 2} |> JSON.encode!()', "m.alc:3:26: JSON.encode! takes no tuple, found tuple[integer,integer]"),
                     ('json_options', 'JSON.encode!({1, 2}, [pretty: true])', "m.alc:3:16: JSON.encode! takes no tuple, found tuple[integer,integer]"),
                     ('json_result', 'JSON.encode({1, 2})', "m.alc:3:16: JSON.encode takes no tuple, found tuple[integer,integer]")]
            for name, call, said in cases:
                _, done = program('refused-' + name, f'defmodule M do\n  def main() do\n    IO.inspect({call})\n  end\nend\n', ['check'], None)
                assert done.returncode != 0 and said in done.stdout + done.stderr, (name, done.stdout, done.stderr)

        def refused_signed():
            # x -1, a - against the number after a space: Elixir reads a
            # call of x with -1 and refuses it of a variable, and so is
            # it refused here, with what to write. (f -1 of a function
            # is the call: bare_assert_test.)
            said = 'a - that stands against what follows it, after a space, starts what a is called with, and a is a binding: put a space after the - to subtract'
            for name, line, column in (('signed', 'IO.inspect(a -1)', 18), ('signed_tested', 'if a -n > 3 do IO.puts("y") end', 13)):
                _, done = program('refused-' + name, f'defmodule M do\n  def main() do\n    a = 5\n    n = 1\n    {line}\n    IO.inspect(a - n)\n  end\nend\n', ['check'], None)
                assert done.returncode != 0 and f'm.alc:5:{column}: {said}' in done.stdout + done.stderr, (name, done.stdout, done.stderr)

        def refused_asked():
            # A function asked for the empty tuple, fn[..., tuple[]], that
            # ends in IO.puts (of a file too) gives :ok, as Elixir's does:
            # it is refused with the type to write, and is not made to
            # give {}. What is written of a function never changes what
            # it gives (tests/elixir/asked_results runs those that are
            # taken).
            said = "this function ends in what gives :ok, as Elixir's does, and fn[integer,tuple[]] asks for the empty tuple: write atom for what it gives, fn[integer,atom], or end it with {}"
            cases = [('bound', '    f: fn[integer, tuple[]] = fn x -> IO.puts("side #{x}") end\n    IO.inspect(f.(0))\n', '4:39'),
                     ('given', '    IO.inspect(ap(fn x -> IO.puts("side #{x}") end))\n', '4:27'),
                     ('written', '    f: fn[integer, tuple[]] = fn x -> IO.write("side #{x}") end\n    IO.inspect(f.(0))\n', '4:39'),
                     ('to_file', '    f: fn[integer, tuple[]] = fn x -> IO.puts(:stderr, "side #{x}") end\n    IO.inspect(f.(0))\n', '4:39'),
                     ('one_way', '    f: fn[integer, tuple[]] = fn x -> if x > 0 do IO.puts("more") else {} end end\n    IO.inspect(f.(0))\n', '4:39'),
                     ('listed', '    r: list[tuple[]] = Enum.map([0, 1], fn x -> IO.puts("side #{x}") end)\n    IO.inspect(r)\n', '4:49')]
            for name, lines, place in cases:
                _, done = program('refused-asked_' + name, 'defmodule M do\n  def ap(f: fn[integer, tuple[]]): tuple[] do f.(0) end\n  def main() do\n' + lines + '  end\nend\n', ['check'], None)
                assert done.returncode != 0 and f'm.alc:{place}: {said}' in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            # A write to a file gives :ok as well, however the file was
            # opened (it was a compile error with no place): bound, given
            # to a module function and to a function value's parameter.
            for way, opened in (('elixir', '{:ok, file} = File.open("w.txt", [:write])'), ('alchem', 'ok(file) = File.open("w.txt", [:write])')):
                filed = [('bound', '    f: fn[integer, tuple[]] = fn x -> IO.puts(file, "side #{x}") end\n    IO.inspect(f.(0))\n', '5:39'),
                         ('given', '    IO.inspect(ap(fn x -> IO.write(file, "side #{x}") end))\n', '5:27'),
                         ('local', '    g = fn(h: fn[integer, tuple[]]): integer do 1 end\n    IO.inspect(g.(fn x -> IO.binwrite(file, "side #{x}") end))\n', '6:27')]
                for name, lines, place in filed:
                    _, done = program('refused-asked_file_' + way + '_' + name, 'defmodule M do\n  def ap(f: fn[integer, tuple[]]): tuple[] do f.(0) end\n  def main() do\n    ' + opened + '\n' + lines + '  end\nend\n', ['check'], None)
                    assert done.returncode != 0 and f'm.alc:{place}: {said}' in done.stdout + done.stderr, (opened, name, done.stdout, done.stderr)
            # A for whose body ends in IO.puts gives :ok for each element,
            # as Elixir's does, where a list of empty tuples is asked of
            # it (a function's result, a binding's type, a parameter's):
            # refused the same way, not made to give [{}, {}].
            said = "this for ends in what gives :ok, as Elixir's does, and list[tuple[]] asks for the empty tuple: write atom for what it gives, list[atom], or end it with {}"
            heads = {'result': ('  def show(items: list[string]): list[tuple[]] do\n    for item <- items do\n      IO.puts("item " <> item)\n    end\n  end\n', '    IO.inspect(show(["a", "b"]))\n', '4:7'),
                     'bound': ('', '    r: list[tuple[]] = for item <- ["a"] do\n      IO.puts(item)\n    end\n    IO.inspect(r)\n', '4:7'),
                     'given': ('  def count(xs: list[tuple[]]): integer do length(xs) end\n', '    IO.inspect(count(for item <- ["a"] do IO.puts(item) end))\n', '4:43'),
                     'branched': ('', '    r: list[tuple[]] = for item <- ["a"] do\n      if item == "a" do IO.puts(item) else IO.write(item) end\n    end\n    IO.inspect(r)\n', '4:7')}
            # A function whose written result is the empty tuple, or one
            # that may be nil, likewise (it was refused as not returning),
            # and IO.puts as a map's value or a tuple's element, where
            # the empty tuple is asked: refused, never written as {}.
            heads.update({'def': ('  def one(s: string): tuple[] do\n    IO.puts(s)\n  end\n', '    IO.inspect(one("a"))\n', "3:5: this function ends in what gives :ok, as Elixir's does, and tuple[] asks for the empty tuple: write atom for what it gives, or end it with {}"),
                          'option': ('  def one(s: string): option[tuple[]] do\n    if s == "" do nil else IO.puts(s) end\n  end\n', '    IO.inspect(one("a"))\n', "3:5: this function ends in what gives :ok, as Elixir's does, and option[tuple[]] asks for the empty tuple: write atom for what it gives, option[atom], or end it with {}"),
                          'valued': ('  def show(items: list[string]): map[string, tuple[]] do\n    Map.new(items, fn i -> {i, IO.puts(i)} end)\n  end\n', '    IO.inspect(show(["a"]))\n', '3:32: expected tuple[], found atom'),
                          'element': ('  def show(s: string): tuple[integer, tuple[]] do\n    {1, IO.puts(s)}\n  end\n', '    IO.inspect(show("a"))\n', '3:9: expected tuple[], found atom')})
            for name, (before, lines, place) in heads.items():
                _, done = program('refused-asked_for_' + name, 'defmodule M do\n' + before + '  def main() do\n' + lines + '  end\nend\n', ['check'], None)
                expected = place if ': ' in place else f'{place}: {said}'
                assert done.returncode != 0 and f'm.alc:{expected}' in done.stdout + done.stderr, (name, done.stdout, done.stderr)

        def refused_apart():
            # == and != of two values whose types differ only in which
            # numbers are integers and which floats: Elixir compares those
            # by value ({1, 2} == {1.0, 2.0}), and so do they, part by
            # part (number_equality_test); === and !== of them are false
            # and true. Where a list, a map's keys or a set would be
            # searched for a number of the other kind, which Elixir never
            # finds there, it is not found. A guard compares as a body
            # does, a clause's and a function's.
            _, done = program('apart', 'defmodule M do\n  def main() do\n    a = {1, [2]}\n    b = {1.0, [2.0]}\n    IO.inspect({a == b, a != b, a === b, a !== b})\n  end\nend\n', ['run'], None)
            assert (done.returncode, done.stdout) == (0, '{true, false, false, true}\n'), done
            _, done = program('apart_guard', 'defmodule M do\n  def same(x, y) when x == y, do: 1\n  def same(_, _), do: 2\n  def main() do\n    a = [1]\n    b = [1.0]\n    IO.inspect({same(a, b), case a do\n      x when x == b -> 1\n      _ -> 2\n    end})\n  end\nend\n', ['run'], None)
            assert (done.returncode, done.stdout) == (0, '{1, 1}\n'), done
            # (A function of untyped parameters that calls give lists of
            # different elements compares them as Elixir does, numbers by
            # their value: JSON.alike_key.)
            _, done = program('apart_each', 'defmodule M do\n  def same(x, y) do\n    if x == y do 1 else 2 end\n  end\n  def main() do\n    IO.inspect({same([1, 2.0], [1.0, 2]), same([1, 2.0], [1, 2])})\n  end\nend\n', ['run'], None)
            assert (done.returncode, done.stdout) == (0, '{1, 1}\n'), done
            # Two values the calls of a function do not always give one
            # type, x == h where one call gives 4 beside ["fig"]: Elixir's
            # answer for each call, false for two types and numbers by
            # their value (JSON.alike_key, which the comparison is written
            # with), of == and of !=.
            taken = [('two_has', 'defmodule M do\n  def has?(_x, []), do: false\n  def has?(x, [h | t]), do: x == h or has?(x, t)\n  def main() do\n    IO.inspect(has?(4, [1, 3]))\n    IO.inspect(has?("kiwi", ["fig"]))\n    IO.inspect(has?(4, ["fig"]))\n  end\nend\n', 'false\nfalse\nfalse\n'),
                     ('two_differ', 'defmodule M do\n  def differ?(a, b), do: a != b\n  def main() do\n    IO.inspect(differ?(1, 2))\n    IO.inspect(differ?(1, "a"))\n  end\nend\n', 'true\ntrue\n'),
                     ('two_first', 'defmodule M do\n  def same(a, b), do: a == b\n  def main() do\n    IO.inspect(same(1, "a"))\n    IO.inspect(same(1, 2))\n    IO.inspect(same("b", "a"))\n  end\nend\n', 'false\nfalse\nfalse\n')]
            for name, body, printed in taken:
                _, done = program(name, body, ['run'], None)
                assert (done.returncode, done.stdout) == (0, printed), (name, done)
            # In a guard, which takes no function written for it, it is
            # refused with the comparison, the call that gave the two
            # types and what to write; and so is a call that gives such a
            # function a type the comparison does not read, a map, there
            # or through a function that calls it.
            one_function = 'is one function for all its calls; call it with values of one type, or write the types of its parameters, name: type'
            unread = "compares values of two types with == or !=, and is given map[atom,integer] here: == of two types the program does not say takes numbers, strings, atoms, booleans, nil, and lists and tuples of them; write the types of"
            has = 'defmodule M do\n  def has?(_x, []), do: false\n  def has?(x, [h | t]), do: x == h or has?(x, t)\n'
            cases = [('two_guard', 'defmodule M do\n  def pick(a, b) when a == b, do: 1\n  def pick(_a, _b), do: 2\n  def main() do\n    IO.inspect(pick(1, 1))\n    IO.inspect(pick("a", 1))\n  end\nend\n', f"m.alc:2:25: a == b compares two values the calls of pick do not always give one type (two at m.alc:6:21): Elixir's == of two types is false, and pick {one_function}"),
                     ('two_map', has + '  def main() do\n    IO.inspect(has?(4, [1, 3]))\n    IO.inspect(has?(4, [%{a: 1}]))\n  end\nend\n', f"m.alc:6:16: has? {unread} has?'s parameters, name: type"),
                     ('two_map_through', has + '  def any_has?(x, lists), do: Enum.any?(lists, fn l -> has?(x, l) end)\n  def main() do\n    IO.inspect(any_has?(4, [[1, 3]]))\n    IO.inspect(any_has?(4, [["fig"]]))\n    IO.inspect(any_has?(4, [[%{a: 1}]]))\n  end\nend\n', f"m.alc:8:16: any_has? {unread} any_has?'s parameters, name: type")]
            for name, body, text in cases:
                _, done = program('refused-' + name, body, ['check'], None)
                assert done.returncode != 0 and text in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            # A reference to a function written for any type, where
            # nothing says what it is to take: refused, with its place.
            _, done = program('refused-generic_reference', 'defmodule M do\n  def keep(x: t): t do x end\n  def main() do\n    f = &keep/1\n    IO.puts(inspect(f.(1)))\n  end\nend\n', ['check'], None)
            assert done.returncode != 0 and 'm.alc:4:9: reference to generic function M.keep needs an expected function type' in done.stdout + done.stderr, (done.stdout, done.stderr)
            _, done = program('two_always', 'defmodule M do\n  def same(a, b), do: a == b\n  def main() do\n    IO.inspect(same(1, "a"))\n  end\nend\n', ['run'], None)
            assert (done.returncode, done.stdout) == (0, 'false\n'), done
            # A list, a map's keys or a set searched for a number of the
            # other kind: never found, as Elixir's.
            _, done = program('apart_found', 'defmodule M do\n  def main() do\n    a = 1\n    b = [1.0, 2.0]\n    m = %{1 => :a}\n    f = 1.0\n    IO.inspect({a in b, Enum.member?(b, a), List.delete(b, a), b -- [a], Map.get(m, f), Map.has_key?(m, f), Map.get(m, f, :none)})\n  end\nend\n', ['run'], None)
            assert (done.returncode, done.stdout) == (0, '{false, false, [1.0, 2.0], [1.0, 2.0], nil, false, :none}\n'), done
            # Computed collections and literal maps follow the same rule.
            _, done = program('apart_in', 'defmodule M do\n  def main() do\n    a = 1\n    b = [1.0, 2.0]\n    IO.inspect(Enum.member?(Enum.reverse(b), a))\n  end\nend\n', ['run'], None)
            assert (done.returncode, done.stdout) == (0, 'false\n'), done
            _, done = program('apart_key', 'defmodule M do\n  def main() do\n    b = 1.0\n    IO.inspect(Map.get(%{1 => :a}, b))\n  end\nend\n', ['run'], None)
            assert (done.returncode, done.stdout) == (0, 'nil\n'), done
            _, done = program('apart_pin', 'defmodule M do\n  def main() do\n    a = 1\n    y = 1.0\n    ^y = a\n    IO.inspect(y)\n  end\nend\n', ['run'], None)
            assert done.returncode != 0 and 'no match of right hand side value:\n\n    1\n' in done.stdout + done.stderr, done
            # Values of types that differ otherwise are never equal.
            _, done = program('differing', 'defmodule M do\n  def main() do\n    a = {1, 2}\n    b = {1, "x"}\n    c = 5\n    IO.inspect({a == b, a != b, c == "five"})\n  end\nend\n', ['run'], None)
            assert (done.returncode, done.stdout) == (0, '{false, true, false}\n'), done

        def refused_both_empty():
            # == and != of two values whose types are their own, but which
            # may be equal all the same: a list of integers and a list of
            # strings are equal where both are empty, and so two maps, two
            # sets, and tuples or lists that hold them. Two names of such
            # types were compared as never equal, false where Elixir gives
            # true. What they give is not known when compiling: refused
            # where the comparison stands, with what to write
            # (tests/elixir/shared_values runs what it says).
            head = 'defmodule M do\n  def ints(n), do: Enum.filter([1, 2, 3], fn x -> x > n end)\n  def texts(n), do: Enum.filter(["a", "b"], fn x -> String.length(x) > n end)\n  def same(a, b), do: a == b\n  def main() do\n    '
            said = ': values of these two types are equal only where the lists, maps or sets in which they differ are empty; test that, each compared with its own empty value'
            lists = 'list[integer] and list[string]'
            for name, body, text in [
                    ('names', 'a = ints(9)\n    b = texts(9)\n    IO.inspect(a == b)', 'm.alc:8:18: == of ' + lists),
                    ('names_not', 'a = ints(9)\n    b = texts(9)\n    IO.inspect(a != b)', 'm.alc:8:18: != of ' + lists),
                    ('names_if', 'a = ints(9)\n    b = texts(9)\n    IO.puts(if a == b, do: "yes", else: "no")', 'm.alc:8:18: == of ' + lists),
                    ('calls', 'IO.inspect(ints(9) == texts(9))', 'm.alc:6:24: == of ' + lists),
                    ('name_call', 'a = ints(9)\n    IO.inspect(a != texts(9))', 'm.alc:7:18: != of ' + lists),
                    ('given', 'IO.inspect(same(ints(9), texts(9)))', 'm.alc:4:25: == of ' + lists),
                    ('maps_keys', 'a = Map.new(ints(9), fn x -> {x, 1} end)\n    b = Map.new(texts(9), fn x -> {x, 1} end)\n    IO.inspect(a == b)', 'm.alc:8:18: == of map[integer,integer] and map[string,integer]'),
                    ('maps_values', 'a = Map.new(ints(9), fn x -> {x, x} end)\n    b = Map.new(ints(9), fn x -> {x, "v"} end)\n    IO.inspect(a == b)', 'm.alc:8:18: == of map[integer,integer] and map[integer,string]'),
                    ('sets', 'a = MapSet.new(ints(9))\n    b = MapSet.new(texts(9))\n    IO.inspect(a == b)', 'm.alc:8:18: == of set[integer] and set[string]'),
                    ('tuples', 'a = {ints(9), 1}\n    b = {texts(9), 1}\n    IO.inspect(a == b)', 'm.alc:8:18: == of tuple[list[integer],integer] and tuple[list[string],integer]'),
                    ('tuples_numbers', 'IO.inspect({ints(9), 1} == {texts(9), 1.0})', 'm.alc:6:29: == of tuple[list[integer],integer] and tuple[list[string],float]'),
                    ('tuples_deep', 'a = {:a, {ints(9), "x"}}\n    b = {:a, {texts(9), "x"}}\n    IO.inspect(a == b)', 'm.alc:8:18: == of tuple[atom,tuple[list[integer],string]] and tuple[atom,tuple[list[string],string]]'),
                    ('lists_of_lists', 'a = [ints(9)]\n    b = [texts(9)]\n    IO.inspect(a != b)', 'm.alc:8:18: != of list[list[integer]] and list[list[string]]'),
                    ('keywords', 'IO.inspect(Enum.map(ints(9), fn x -> {:a, x} end) == Enum.map(texts(9), fn x -> {:a, x} end))', 'm.alc:6:55: == of list[tuple[atom,integer]] and list[tuple[atom,string]]')]:
                _, done = program('refused-both_empty_' + name, head + body + '\n  end\nend\n', ['check'], None)
                assert done.returncode != 0 and text + said in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            # Two that are never equal, whatever they hold, still are false:
            # tuples of other sizes or with a part of another type, and a
            # list beside a set, a map, a string, a tuple or a number.
            _, done = program('both_empty_never', head + 'a = ints(9)\n    b = texts(9)\n    IO.inspect({{a, 1} == {b, "one"}, {a, 1} == {b, 1, 2}, a == MapSet.new(a), a == Map.new(a, fn x -> {x, x} end), a == Enum.join(b), a == {a, 1}, a != length(a)})\n  end\nend\n', ['run'], None)
            assert (done.returncode, done.stdout) == (0, '{false, false, false, false, false, false, true}\n'), done

        def refused_option_atoms():
            # :none and {:some, x} where a value that may be nil is expected
            # or matched: an atom and a tuple like any other. They were
            # taken for the two ways a value that may be nil is held, so
            # :none was written as nil and {:some, 5} as 5, and a pattern
            # of them took nil and the value: a wrong answer and no message.
            # Where they stand beside the value in a list, a tuple or an
            # arm they are themselves now (tests/elixir/option_atoms);
            # where a name is bound to the value or to them, or the value
            # is compared or matched with them, it is refused as it is for
            # any other atom or tuple.
            head = 'defmodule Main do\n  def text(n), do: Map.get(%{1 => "x"}, n)\n  def count(n), do: Map.get(%{1 => 5}, n)\n  def shown(v), do: if(v == nil, do: "nil", else: inspect(v))\n'
            for name, extra, body, said in [
                    ('text_case_named_none', '', 'r =\n      case n do\n        1 -> "x"\n        2 -> nil\n        _ -> :none\n      end\n\n    r', 'm.alc:11:14: expected option[string], found atom'),
                    ('text_with_named_none', '', 'r = with v when is_binary(v) <- text(n), do: v, else: (_ -> :none)\n    r', 'm.alc:7:65: expected option[string], found atom'),
                    ('text_equal_none', '', 'text(n) == :none', 'm.alc:7:16: expected option[string], found atom'),
                    ('text_not_equal_none', '', 'text(n) != :none', 'm.alc:7:16: expected option[string], found atom'),
                    ('count_case_named_some_t', '', 'r =\n      case n do\n        1 -> 5\n        2 -> nil\n        _ -> {:some, 5}\n      end\n\n    r', 'm.alc:11:14: expected option[integer], found tuple[atom,integer]'),
                    ('count_with_named_some_t', '', 'r = with v when is_integer(v) <- count(n), do: v, else: (_ -> {:some, 5})\n    r', 'm.alc:7:67: expected option[integer], found tuple[atom,integer]'),
                    ('count_equal_some_t', '', 'count(n) == {:some, 5}', 'm.alc:7:17: expected option[integer], found tuple[atom,integer]'),
                    ('pattern_with_clause_none', '', 'with :none <- text(n), do: "took it"', 'm.alc:7:10: pattern type does not match string'),
                    ('pattern_guard_none', '', 'case text(n) do\n      v when v == :none -> "took it"\n      _ -> "other"\n    end', 'm.alc:8:19: expected option[string], found atom'),
                    ('pattern_match_some_p', '', 'try do\n      {:some, v} = text(n)\n      "took " <> inspect(v)\n    rescue\n      MatchError -> "no match"\n    end', 'm.alc:8:7: tuple pattern arity/type mismatch'),
                    ('pattern_case_first_none', '', 'case text(n) do\n      :none -> "took it"\n      nil -> "nil"\n      v -> v\n    end', 'm.alc:8:7: pattern type does not match string'),
                    ('pattern_clause_none', '  def pick(:none), do: "took it"\n  def pick(nil), do: "nil"\n  def pick(v), do: v\n', 'pick(text(n))', 'm.alc:7:20: expected string, found atom'),
                    ('pattern_case_only_some_p', '', 'case text(n) do\n      {:some, v} -> "took " <> inspect(v)\n      _ -> "other"\n    end', 'm.alc:8:7: tuple pattern arity/type mismatch')]:
                source = head + extra + '\n  def go(n) do\n    ' + body + '\n  end\n\n  def main() do\n    IO.inspect(go(1))\n    IO.inspect(go(2))\n    IO.inspect(go(3))\n  end\nend\n'
                _, done = program('refused-option_atoms_' + name, source, ['check'], None)
                assert done.returncode != 0 and said in done.stdout + done.stderr, (name, done.stdout, done.stderr)

        def refused_defaults():
            # A default that is no constant is given by a clause of fewer
            # parameters (default_arguments_test); it sees no parameter, as
            # Elixir's does not, and one that names one is refused on its
            # line.
            _, done = program('refused-default_names', 'defmodule M do\n  def next(a, b \\\\ a + 1), do: {a, b}\n  def main() do\n    IO.inspect(next(1))\n  end\nend\n', ['check'], None)
            assert done.returncode != 0 and 'm.alc:2:' in done.stdout + done.stderr and 'undefined binding a' in done.stdout + done.stderr, done
            # Written with types and a result's type.
            _, done = program('default_typed', 'defmodule M do\n  def run(x: integer, g: fn[integer, integer] \\\\ fn(a: integer): integer do a + 1 end): integer do\n    g(x)\n  end\n  def main() do\n    IO.inspect({run(1), run(1, fn(a: integer): integer do a * 5 end)})\n  end\nend\n', ['run'], None)
            assert (done.returncode, done.stdout) == (0, '{2, 5}\n'), done

        def refused_calendar():
            # A calendar sigil takes the text Elixir's does: a date and a
            # time apart by one space or a T, every number of its width,
            # nothing around it, and a ~U's offset UTC's. Each other is
            # refused on its line, as Elixir refuses it when compiling.
            cases = [('two_spaces', '~N[2026-01-05  13:04:05]', 'NaiveDateTime'),
                     ('utc_two_spaces', '~U[2026-01-05  13:04:05Z]', 'DateTime'),
                     ('one_digit_hour', '~N[2026-01-05 1:04:05]', 'NaiveDateTime'),
                     ('time_one_digit_hour', '~T[1:02:03]', 'Time'),
                     ('spaced_after', '~N[2026-01-05 13:04:05 ]', 'NaiveDateTime'),
                     ('spaced_date', '~D[ 2026-01-05 ]', 'Date'),
                     ('utc_offset', '~U[2026-01-05 13:04:05+02:00]', 'DateTime'),
                     ('utc_minus_zero', '~U[2026-01-05 13:04:05-00:00]', 'DateTime')]
            for name, sigil, kind in cases:
                _, done = program('refused-calendar_' + name, 'defmodule M do\n  def main() do\n    d = ' + sigil + '\n    IO.inspect(d)\n  end\nend\n', ['check'], None)
                text = sigil[3:-1]
                assert done.returncode != 0 and f'm.alc:3:9: ~{sigil[1]} needs a valid ISO 8601 {kind}, found {text}' in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            _, done = program('calendar_taken', 'defmodule M do\n  def main() do\n    IO.inspect(~N[2026-01-05 13:04:05])\n    IO.inspect(~N[2026-01-05T13:04:05.5])\n    IO.inspect({~T[01:02:03], ~U[2026-01-05 13:04:05Z]})\n    IO.inspect(~U[2026-01-05 13:04:05+00:00])\n  end\nend\n', ['run'], None)
            assert (done.returncode, done.stdout) == (0, '~N[2026-01-05 13:04:05]\n~N[2026-01-05 13:04:05.5]\n{~T[01:02:03], ~U[2026-01-05 13:04:05Z]}\n~U[2026-01-05 13:04:05Z]\n'), done

        def refused_tuples():
            # Tuple's functions write a tuple out, so they take a
            # tuple whose size is known and an index or a count
            # written as a number.
            cases = [('tuple_several', 'Tuple.to_list({1, "a"})', 'm.alc:3:16: Tuple.to_list of a tuple of several types, tuple[integer,string]: write the list, [elem(t, 0), elem(t, 1)]'),
                     ('tuple_empty', 'Tuple.to_list({})', 'm.alc:3:16: Tuple.to_list of an empty tuple gives an empty list of no type: write []'),
                     ('tuple_list', 'Tuple.to_list([1])', 'm.alc:3:30: Tuple.to_list needs a tuple, found list[integer]'),
                     ('tuple_beyond', 'Tuple.delete_at({1, 2}, 2)', 'm.alc:3:40: Tuple.delete_at: index 2 is out of bounds for a tuple of 2'),
                     ('tuple_past', 'Tuple.insert_at({1, 2}, 3, 0)', 'm.alc:3:40: Tuple.insert_at: index 3 is out of bounds for a tuple of 2'),
                     ('tuple_counted', 'Tuple.duplicate(1, Enum.count([1]))', 'm.alc:3:35: Tuple.duplicate needs an integer written out for its count, since each element of a tuple has its own type'),
                     ('tuple_texts', 'Tuple.sum({1, "a"})', 'm.alc:3:26: Tuple.sum needs a tuple of numbers, found tuple[integer,string]'),
                     ('tuple_unknown', 'Tuple.append({1}, 2)', 'm.alc:3:16: undefined function Tuple.append'),
                     ('tuple_arity', 'Tuple.to_list({1}, 2)', 'm.alc:3:16: Tuple.to_list takes 1 argument')]
            for name, call, said in cases:
                _, done = program('refused-' + name, f'defmodule M do\n  def main() do\n    IO.inspect({call})\n  end\nend\n', ['check'], None)
                assert done.returncode != 0 and said in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            # Elixir's references, which are integers here, said so where
            # one is asked for; and Keyword.keyword? of a value whose type
            # does not say whether it is a keyword list.
            for name, call, said in [('reference_tested', 'is_reference(1)', 'm.alc:3:16: is_reference is not here: a reference is an integer (Process.monitor gives one), so is_integer is the test of one'),
                                     ('reference_made', 'make_ref()', 'm.alc:3:16: make_ref is not here: a reference is an integer (Process.monitor gives one)')]:
                _, done = program('refused-' + name, f'defmodule M do\n  def main() do\n    IO.inspect({call})\n  end\nend\n', ['check'], None)
                assert done.returncode != 0 and said in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            # A function given to a parameter that another call gives a
            # value that is no function, said with what to write; nil after
            # a function among what a function gives, with the @spec; and
            # a function that may be nil compared with nil.
            beside = ': one call gives this parameter a function and another gives it a value that is not a function, which is not taken; give the function a function of its own (def run(f) when is_function(f)), or give every call a function (fn -> value end)'
            for name, source, said in [('fn_beside', 'defmodule M do\n  def kind(x) when is_function(x), do: :function\n  def kind(x) when is_integer(x), do: :integer\n  def kind(_), do: :other\n  def main() do\n    IO.inspect({kind(fn -> 1 end), kind(3), kind("a")})\n  end\nend\n', 'm.alc:2:20: is_function(x)' + beside),
                                       ('fn_beside_counted', 'defmodule M do\n  def run(x) when is_function(x, 0), do: x.()\n  def run(x), do: x\n  def main() do\n    IO.inspect({run(fn -> 1 end), run(3)})\n  end\nend\n', 'm.alc:2:19: is_function(x, n)' + beside),
                                       ('fn_beside_built', 'defmodule M do\n  def shape(x) when is_function(x), do: :function\n  def shape(x) when is_list(x), do: :list\n  def shape(_), do: :plain\n  def main() do\n    IO.inspect({shape(fn -> 1 end), shape([1, 2]), shape(7)})\n  end\nend\n', ': a function given here' + beside),
                                       ('fn_then_nil', 'defmodule M do\n  def pick(1), do: fn x -> x + 1 end\n  def pick(_), do: nil\n  def main() do\n    IO.inspect(is_nil(pick(2)))\n  end\nend\n', 'm.alc:3:20: expected fn[integer,integer], found atom: a function here and nil there; write what it gives, @spec name(...) :: (integer -> integer) | nil'),
                                       ('fn_nil_compared', 'defmodule M do\n  def main() do\n    handlers = %{add: fn a -> a + 1 end}\n    g = Map.get(handlers, :none)\n    IO.inspect(g == nil)\n  end\nend\n', 'm.alc:5:18: a function that may be nil is not compared with nil: write is_nil(f), or not is_nil(f), which asks the same')]:
                _, done = program('refused-' + name, source, ['check'], None)
                assert done.returncode != 0 and said in done.stdout + done.stderr, (name, done.stdout, done.stderr)
            _, done = program('refused-keyword_several', 'defmodule M do\n  def ask(x) when is_list(x), do: Keyword.keyword?(x)\n  def ask(_), do: false\n  def main() do\n    IO.inspect({ask([a: 1]), ask("a"), ask([1])})\n  end\nend\n', ['check'], None)
            assert done.returncode != 0 and 'm.alc:2:35: Keyword.keyword? of a AlchemMessages.message is not known when compiling: its values are of several types; ask it of a value of one type' in done.stdout + done.stderr, (done.stdout, done.stderr)

        def settled():
            work, done = program('settled', UNSETTLED, ['fmt'], None)
            once = (work / 'm.alc').read_text()
            assert done.returncode == 0 and once != UNSETTLED, (done, once)
            checked_once = subprocess.run([str(alchem), 'fmt', '--check', 'm.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
            assert (checked_once.returncode, checked_once.stdout, checked_once.stderr) == (0, '', ''), ('one pass of fmt is not what --check accepts', checked_once)
            again = subprocess.run([str(alchem), 'fmt', 'm.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
            twice = (work / 'm.alc').read_text()
            assert again.returncode == 0 and twice == once, ('a second pass of fmt changes what the first wrote', [(a, b) for a, b in zip(once.split('\n'), twice.split('\n')) if a != b][:6])
            ran = subprocess.run([str(alchem), 'run', 'm.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
            assert (ran.returncode, ran.stderr) == (0, '') and ran.stdout.startswith('[{"a", "x0y"}]\n{"ab", [5, 7], 2}\n{:ok, {"ab", [4]}}\n'), ran

        def kept_typed():
            work, done = program('kept_typed', KEPT_TYPED, ['fmt'], None)
            assert done.returncode == 0 and (work / 'm.alc').read_text() == KEPT_TYPED, (done, (work / 'm.alc').read_text())
            ran = subprocess.run([str(alchem), 'run', 'm.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
            assert (ran.returncode, ran.stdout, ran.stderr) == (0, 'Ann (33)\n{"l", [4]}\nn3\n', ''), ran

        def kept_with():
            work, done = program('kept_with', KEPT_WITH, ['fmt'], None)
            assert done.returncode == 0 and (work / 'm.alc').read_text() == KEPT_WITH, (done, (work / 'm.alc').read_text())
            ran = subprocess.run([str(alchem), 'run', 'm.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
            assert (ran.returncode, ran.stdout, ran.stderr) == (0, '{{:ok, 7}, :error, :error}\n{{:ok, 3}, :error, :error}\n{6, 1}\n', ''), ran

        def kept_docs():
            # A doc written as a heredoc, ~s or ~S stays as it is written,
            # as Elixir's formatter leaves it, in a file and in a script.
            text = (ROOT / 'tests/elixir/doc_forms.alc').read_text()
            work, done = program('kept_docs', text, ['fmt'], None)
            assert done.returncode == 0 and (work / 'm.alc').read_text() == text, (done, (work / 'm.alc').read_text())

        def kept_texts():
            # What a string holds is printed as it is written, whatever code
            # it reads as: every line of the programs of tests/elixir, in a
            # raw heredoc of a file that is imported (one in five of them on
            # a pull request, every one in the nightly and requested runs),
            # and one in forty of those in a heredoc and in a string over many lines, whose
            # escapes take the compiler much longer to read.
            lines = list(dict.fromkeys(line.rstrip() for path in sorted((ROOT / 'tests/elixir').glob('*.exs')) for line in path.read_text().split('\n')))
            lines = [line for line in lines if line and '"""' not in line and all(c >= ' ' or c == '\t' for c in line)]
            assert len(lines) > 10000, len(lines)
            lines = lines if every else lines[::5]
            plain = [line.replace('\\', '\\\\').replace('#{', '\\#{') for line in lines]
            nl = '\n'
            module = ('defmodule Held do\n  def raw() do\n    ~S"""\n' + nl.join('    ' + line for line in lines) + '\n    """\n  end\n\n  def plain() do\n    """\n'
                      + nl.join('    ' + line for line in plain[::40]) + '\n    """\n  end\n\n  def quoted() do\n    "' + nl.join(plain[::40]).replace('"', '\\"') + '\n"\n  end\nend\n')
            work = base / 'work' / 'kept_texts'
            work.mkdir(parents=True)
            (work / 'held.alc').write_text(module)
            (work / 'm.alc').write_text('defmodule M do\n  import "held.alc"\n\n  def main() do\n    IO.write(Held.raw())\n    IO.write(Held.plain())\n    IO.write(Held.quoted())\n  end\nend\n')
            done = subprocess.run([str(alchem), 'run', 'm.alc'], capture_output=True, cwd=work, env=env, timeout=600)
            text = nl.join(lines) + nl + (nl.join(lines[::40]) + nl) * 2
            wrong = [(a, b) for a, b in zip(done.stdout.decode().split(nl), text.split(nl)) if a != b][:3]
            assert done.returncode == 0 and done.stdout == text.encode(), (done.returncode, wrong, done.stderr[-600:])

        def kept_spelled():
            work, done = program('kept_spelled', KEPT_SPELLED, ['fmt'], None)
            assert done.returncode == 0 and (work / 'm.alc').read_text() == KEPT_SPELLED, (done, (work / 'm.alc').read_text())

        def together():
            # alchem test runs a directory's files at once: two that each
            # wait for the other's mark pass only so; and what a directory's
            # tests print is what one after another gives (-jobs 1).
            work = base / 'work' / 'together'
            (work / 'meet').mkdir(parents=True)
            for me, other in (('a', 'b'), ('b', 'a')):
                (work / 'meet' / f'meet_{me}_test.alc').write_text(MEET.replace('NAME', me.upper()).replace('OTHER', other).replace('ME', me).replace('DIR', str(work)))
            done = subprocess.run([str(alchem), 'test', '-seed', '1', '-jobs', '2', 'meet'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
            assert done.returncode == 0 and re.search(r'^2 tests, 0 failures$', done.stdout, re.M), ('meet', done.stdout[-2000:], done.stderr[-1000:])
            # Five files that end in another order than they are run in
            # (each waits its own time before it prints), one with a test
            # that fails: at once they print what one after another prints,
            # the failure in its place. (examples/kv's tests were run twice
            # for this, some twenty seconds of the processors, and end in
            # the order they start in; the suites run them once.)
            (work / 'order').mkdir()
            for name, wait in ORDER.items():
                (work / 'order' / f'{name}_test.alc').write_text(ORDERED.replace('NAME', name.upper()).replace('ME', name).replace('WAIT', str(wait)).replace('SUM', '3' if name == 'e' else '2'))
            runs = [subprocess.run([str(alchem), 'test', '-seed', '3', '-jobs', jobs, 'order'], capture_output=True, text=True, cwd=work, env=env, timeout=600) for jobs in ('1', '4')]
            shown = [[line for line in r.stdout.split('\n') if not line.startswith('Finished in')] for r in runs]
            first = [line.lstrip('.')[0] for line in shown[0] if line.lstrip('.').endswith(' one')]
            assert [r.returncode for r in runs] == [1, 1] and shown[0] == shown[1] and '10 tests, 1 failure' in shown[0] and 'order/e_test.alc:5:5: assertion failed' in runs[0].stdout, ('tests at once', runs[0].stdout[-1500:], runs[1].stdout[-1500:])
            # The order is one in which a file that waits long comes before
            # files that do not wait: at once, those end first.
            assert sorted(first) == sorted(ORDER) and any(ORDER[a] > ORDER[b] + 100 for i, a in enumerate(first) for b in first[i + 1:]), first

        def fetched():
            # A package's file, read from the package cache, is checked as a
            # file beside the program is (#402): its tagged results build, and
            # a refusal in it names the file and its line.
            cache = base / 'package-cache'
            files = cache / 'packages' / 'example.com' / 'acme' / 'tagged@v1.0.0' / 'files'
            files.mkdir(parents=True)
            (files.parent / 'h1').write_text('h1:Tagged=\n')
            (files / 'tagged.alc').write_text(PACKAGED)
            (files / 'broken.alc').write_text('defmodule Broken do\n  def bad(): integer do\n    "x"\n  end\nend\n')
            work = base / 'work' / 'fetched'
            work.mkdir(parents=True)
            (work / 'm.alc').write_text('defmodule M do\n  import "example.com/acme/tagged@v1.0.0/tagged.alc"\n\n  def main() do\n'
                                        '    IO.inspect({Tagged.parsed("YWJj"), Tagged.parsed("%"), Tagged.held(), Tagged.both("12", "YWI=")})\n  end\nend\n')
            (work / 'b.alc').write_text('defmodule B do\n  import "example.com/acme/tagged@v1.0.0/broken.alc"\n\n  def main() do\n    IO.inspect(Broken.bad())\n  end\nend\n')
            fenv = dict(env, ALCHEM_CACHE=str(cache))
            done = subprocess.run([str(alchem), 'run', 'm.alc'], capture_output=True, text=True, cwd=work, env=fenv, timeout=600)
            assert (done.returncode, done.stdout, done.stderr) == (0, '{3, -1, 7, {12, 2}}\n', ''), done
            done = subprocess.run([str(alchem), 'check', 'b.alc'], capture_output=True, text=True, cwd=work, env=fenv, timeout=600)
            assert done.returncode != 0 and f'{files}/broken.alc:3:' in done.stdout + done.stderr and 'E_COMPILE' not in done.stdout + done.stderr, done

        def refused_doctested():
            # A test file with a doctest is checked as one without (#607):
            # what is wrong in a test, in a function of the file or in the
            # module documented is said where it is, by test and by check.
            work = base / 'work' / 'refused_doctested'
            work.mkdir(parents=True)
            module = 'defmodule M do\n  @doc """\n  Doubles.\n\n      alx> M.double(2)\n      4\n  """\n  def double(n: integer): integer do n * 2 end\nend\n'
            tests = 'defmodule MTest do\n  import "m.alc"\n  doctest M\n\n  def helper(): integer do 3 end\n\n  test "t" do\n    assert M.double(helper()) == 6\n  end\nend\n'
            for changed, place in [(('m_test.alc', 'M.double(helper())', 'String.length(helper())'), 'm_test.alc:8:26: expected string, found integer'),
                                   (('m_test.alc', 'do 3 end', 'do "3" end'), 'm_test.alc:5:28: expected integer, found string'),
                                   (('m_test.alc', '== 6', '== six'), 'm_test.alc:8:34: undefined binding six'),
                                   (('m.alc', 'n * 2', 'n * two'), 'm.alc:8:42: undefined binding two')]:
                name, before, after = changed
                for file, text in (('m.alc', module), ('m_test.alc', tests)):
                    (work / file).write_text(text.replace(before, after) if file == name else text)
                for command in ('test', 'check'):
                    done = subprocess.run([str(alchem), command, 'm_test.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
                    assert done.returncode == 1 and place in done.stdout + done.stderr and 'E_COMPILE' not in done.stdout + done.stderr, (command, place, done)

        def refused_unnamed():
            # Every module of a file is checked, as Elixir compiles every one,
            # whether the program names it or not: in the file run, checked or
            # built, in a script and in a file imported.
            work = base / 'work' / 'refused_unnamed'
            work.mkdir(parents=True)
            unnamed = 'defmodule Unnamed do\n  def f(), do: nope(1)\n  def g(x), do: x\nend\n'
            named = 'defmodule Main do\n  def main() do\n    IO.puts("ran")\n  end\nend\n\n'
            (work / 'm.alc').write_text(named + unnamed)
            (work / 'm.exs').write_text(unnamed + '\nIO.puts("ran")\n')
            (work / 'lib.alc').write_text('defmodule Lib do\n  def one(), do: 1\nend\n\n' + unnamed)
            (work / 'over.alc').write_text('defmodule Over do\n  import "lib.alc"\n\n  def main() do\n    IO.inspect(Lib.one())\n  end\nend\n')
            (work / 'over_test.alc').write_text('defmodule OverTest do\n  import "lib.alc"\n\n  test "one" do\n    assert Lib.one() == 1\n  end\nend\n')

            def ran(*arguments):
                done = subprocess.run([str(alchem), *arguments], capture_output=True, text=True, cwd=work, env=env, timeout=600)
                return done.returncode, done.stdout + done.stderr
            for arguments, place in [(('check', 'm.alc'), 'm.alc:8:16'), (('run', 'm.alc'), 'm.alc:8:16'), (('build', '-o', 'made', 'm.alc'), 'm.alc:8:16'), (('m.exs',), 'm.exs:2:16'),
                                     (('check', 'over.alc'), 'lib.alc:6:16'), (('check', 'lib.alc'), 'lib.alc:6:16'), (('test', 'over_test.alc'), 'lib.alc:6:16')]:
                status, said = ran(*arguments)
                assert status == 1 and f'{place}: undefined function nope' in said, (arguments, place, status, said)
            # What nothing calls has types nothing says: a server the program
            # does not start is no error, as Elixir runs the file.
            (work / 'server.exs').write_text('defmodule Unstarted do\n  use GenServer\n\n  def init(items), do: {:ok, items}\n  def handle_call(:pop, _from, [top | rest]), do: {:reply, top, rest}\nend\n\nIO.puts("ran")\n')
            assert ran('server.exs') == (0, 'ran\n'), ran('server.exs')
            # Put right, they are taken, and one put wrong again is refused
            # though the program itself, kept from the run before, is the same.
            for name in ('m.alc', 'm.exs', 'lib.alc'):
                (work / name).write_text((work / name).read_text().replace('nope(1)', 'g(1)'))
            assert ran('run', 'm.alc') == (0, 'ran\n') and ran('m.exs') == (0, 'ran\n') and ran('run', 'over.alc') == (0, '1\n') and ran('check', 'lib.alc') == (0, '')
            (work / 'm.alc').write_text(named + unnamed)
            assert ran('run', 'm.alc')[0] == 1

        def imports_within():
            # Any module of a file imports what is beside the file, as its
            # first does: named by the program or not, from a file of several
            # modules, in one that is imported, and what is wrong there is
            # said with the import as it is written.
            work = base / 'work' / 'imports_within'
            (work / 'sub').mkdir(parents=True)
            for path, text in {'sub/c.alc': 'defmodule C do\n  def c(), do: "c"\nend\n', 'sub/several.alc': 'defmodule S.One do\n  def s(), do: "s1"\nend\n\ndefmodule S.Two do\n  def s(), do: "s2"\nend\n',
                               'top.alc': 'defmodule Top do\n  def t(), do: "t"\nend\n',
                               'sub/ab.alc': 'defmodule A do\n  def main() do\n    IO.puts(B.b())\n  end\nend\n\ndefmodule B do\n  import "c.alc"\n  import "several.alc"\n  import "../top.alc"\n\n  def b(), do: C.c() <> S.One.s() <> S.Two.s() <> Top.t()\nend\n\n'
                                             'defmodule Unnamed do\n  import "c.alc"\n\n  def u(), do: C.c()\nend\n',
                               'over.alc': 'defmodule Over do\n  import "sub/ab2.alc"\n\n  def main() do\n    IO.puts(B.b())\n  end\nend\n'}.items():
                (work / path).write_text(text)
            (work / 'sub/ab2.alc').write_text((work / 'sub/ab.alc').read_text().replace('main()', 'first()'))
            for name in ('sub/ab.alc', 'over.alc'):
                done = subprocess.run([str(alchem), 'run', name], capture_output=True, text=True, cwd=work, env=env, timeout=600)
                assert (done.returncode, done.stdout, done.stderr) == (0, 'cs1s2t\n', ''), (name, done)
            (work / 'sub/ab.alc').write_text((work / 'sub/ab.alc').read_text().replace('  import "c.alc"\n\n', '  import "nowhere.alc"\n\n'))
            done = subprocess.run([str(alchem), 'check', 'sub/ab.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
            assert done.returncode == 1 and f'ab.alc:16:3: import "nowhere.alc": {work}/sub/nowhere.alc: read source: ' in done.stderr, done

        def refused_requires():
            # require "alchem" names the release a file needs. One of any other
            # package did nothing: it is refused, with the import to write.
            work = base / 'work' / 'refused_requires'
            work.mkdir(parents=True)
            source = 'defmodule M do\n  require "alchem" "v0.4.0"\n  require "github.com/x/y" "v1.0.0"\n\n  def main() do\n    IO.puts("ran")\n  end\nend\n'
            (work / 'm.alc').write_text(source)
            for command in ('check', 'run', 'build'):
                done = subprocess.run([str(alchem), command, 'm.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
                assert done.returncode == 1 and done.stdout == '' and 'm.alc:3:3: require "github.com/x/y" brings nothing in: import a file of the package, import "github.com/x/y@v1.0.0/file.alc"; only require "alchem" is read, for the release the file needs' in done.stderr, done
            (work / 'm.alc').write_text(source.replace('  require "github.com/x/y" "v1.0.0"\n', ''))
            done = subprocess.run([str(alchem), 'run', 'm.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
            assert (done.returncode, done.stdout, done.stderr) == (0, 'ran\n', ''), done

        def said_as_json():
            # build --json says what is wrong as check --json does, for each
            # of the ways a program is refused.
            work = base / 'work' / 'said_as_json'
            work.mkdir(parents=True)
            good = 'defmodule M do\n  def main() do\n    IO.puts("x")\n  end\nend\n'
            (work / 'inner.alc').write_text('defmodule Inner do\n  def one(): string do\n    1\n  end\nend\n')
            for name, text, file, line, column, message in [
                    ('type', good.replace('IO.puts("x")', 'x: string = 5'), 'type.alc', 3, 17, 'expected string, found integer'),
                    ('syntax', good.replace('main()', 'main('), 'syntax.alc', 3, 5, None),
                    ('within', good.replace('  def main', '  import "inner.alc"\n  def main'), 'inner.alc', 3, 5, 'expected string, found integer'),
                    ('absent', good.replace('  def main', '  import "nowhere.alc"\n  def main'), 'absent.alc', 2, 3, None)]:
                (work / f'{name}.alc').write_text(text)
                said = {}
                for command in ('check', 'build'):
                    done = subprocess.run([str(alchem), command, '--json', f'{name}.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
                    assert done.returncode == 1 and done.stdout == '', done
                    said[command] = json.loads(done.stderr)
                got = said['build']
                assert said['check'] == got and (got['file'], got['line'], got['column']) == (str(work / file), line, column) and message in (None, got['message']), (name, said)
            (work / 'mainless.alc').write_text('defmodule M do\n  def one(), do: 1\nend\n')
            done = subprocess.run([str(alchem), 'build', '--json', 'mainless.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
            assert json.loads(done.stderr) == {'file': str(work / 'mainless.alc'), 'line': 1, 'column': 1, 'message': 'missing main/0'}, done

        def checked_directories():
            # check of a directory checks the .alc files under it, those fmt
            # formats, and says each thing wrong once, where it is; build and
            # run make one program and say which file to name.
            work = base / 'work' / 'checked_directories'
            for path, text in {'app/main.alc': 'defmodule Main do\n  import "lib/a.alc"\n\n  def main() do\n    IO.inspect(A.one())\n  end\nend\n',
                               'app/lib/a.alc': 'defmodule A do\n  def one(), do: 1\nend\n', 'app/test/a_test.alc': 'defmodule ATest do\n  import "../lib/a.alc"\n\n  test "one" do\n    assert A.one() == 1\n  end\nend\n',
                               'app/artifacts/x.alc': 'not a program', 'app/.git/y.alc': 'not a program', 'app/notes.txt': 'x', 'none/notes.txt': 'x'}.items():
                (work / path).parent.mkdir(parents=True, exist_ok=True)
                (work / path).write_text(text)

            def ran(*arguments):
                done = subprocess.run([str(alchem), *arguments], capture_output=True, text=True, cwd=work, env=env, timeout=600)
                return done.returncode, done.stdout, done.stderr.replace(str(work) + '/', '')
            assert ran('check', 'app') == (0, '', '') and ran('check', 'app/') == (0, '', ''), ran('check', 'app')
            assert ran('check', 'none') == (1, '', 'no .alc files found\n'), ran('check', 'none')
            (work / 'app/lib/a.alc').write_text('defmodule A do\n  def one(), do: two\nend\n')
            (work / 'app/test/a_test.alc').write_text((work / 'app/test/a_test.alc').read_text().replace('A.one() == 1', 'three == 1'))
            lines = ['app/lib/a.alc:2:18: undefined binding two', 'app/test/a_test.alc:5:12: undefined binding three']
            assert ran('check', 'app') == (1, '', lines[0] + '\n'), ran('check', 'app')
            (work / 'app/lib/a.alc').write_text('defmodule A do\n  def one(), do: 1\nend\n')
            (work / 'app/lib/b.alc').write_text('defmodule B do\n  def one(), do: two\nend\n')
            assert ran('check', 'app') == (1, '', 'app/lib/b.alc:2:18: undefined binding two\n' + lines[1] + '\n'), ran('check', 'app')
            status, out, said = ran('check', '--json', 'app')
            assert status == 1 and [(j['file'], j['line'], j['column']) for j in map(json.loads, said.splitlines())] == [('app/lib/b.alc', 2, 18), ('app/test/a_test.alc', 5, 12)], said
            # The repository's benchmarks, none of which a gate builds, and
            # the example whose layout had fallen behind the formatter's.
            for arguments in (['check', 'benchmarks'], ['fmt', '--check', 'examples/system']):
                done = subprocess.run([str(alchem), *arguments], capture_output=True, text=True, cwd=REPOSITORY, env=env, timeout=600)
                assert (done.returncode, done.stdout, done.stderr) == (0, '', ''), (arguments, done)
            for command in ('build', 'run'):
                assert ran(command, 'app') == (1, '', f'app is a directory: {command} takes the file of the program, as in alchem {command} app/main.alc\n'), ran(command, 'app')
                assert ran(command, 'none') == (1, '', f'none is a directory: {command} takes the file of the program, the one whose module has main\n'), ran(command, 'none')

        def refused_callers():
            # What is wrong in a file that calls another is said before what
            # it leaves unknown there: the file called is walked first, and
            # had said that no call gives its parameter a type.
            work = base / 'work' / 'refused_callers'
            work.mkdir(parents=True)
            (work / 'under.alc').write_text('defmodule Under do\n  def small(n), do: if(n < 5, do: n)\nend\n')
            (work / 'over_test.alc').write_text('defmodule OverTest do\n  import "over.alc"\n\n  test "over" do\n    Over.go()\n  end\nend\n')
            for body, place in [('assert Under.smaller(1) == 1\n    assert Under.small(9) == nil', 'over.alc:5:12: undefined function Under.smaller'),
                                ('x = five\n    IO.inspect(Under.small(9))', 'over.alc:5:9: undefined binding five'),
                                ('IO.inspect(&Under.small/1)', 'under.alc:2:13: cannot infer the type of parameter 1 of small: no call gives it one; write it, name: type')]:
                (work / 'over.alc').write_text('defmodule Over do\n  import "under.alc"\n\n  def go() do\n    ' + body + '\n    :ok\n  end\nend\n')
                done = subprocess.run([str(alchem), 'check', 'over_test.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
                assert done.returncode == 1 and place in done.stderr, (body, place, done)
            # So within one file: a function before the one whose call of it
            # is wrong, of a value nothing gives, had been said to have no
            # call that gives it a type.
            for body, place in [('IO.inspect(small(String.nothing("a")))', 'one.alc:4:22: undefined function String.nothing'),
                                ('x = five\n    IO.inspect(small(x))', 'one.alc:4:9: undefined binding five'),
                                ('IO.inspect(&small/1)', 'one.alc:2:13: cannot infer the type of parameter 1 of small: no call gives it one; write it, name: type')]:
                (work / 'one.alc').write_text('defmodule One do\n  def small(n), do: if(n < 5, do: n)\n  def main() do\n    ' + body + '\n  end\nend\n')
                done = subprocess.run([str(alchem), 'check', 'one.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
                assert done.returncode == 1 and place in done.stderr, (body, place, done)

        def doctests():
            # The examples of a module's documentation are checked and
            # compiled as code is, each at its line and column of the file
            # they document (#606): values of any type, what is bound, an
            # exception, a value inspect writes; and what is wrong in one, or
            # is not what it says, is said there.
            work = base / 'work' / 'doctests'
            work.mkdir(parents=True)
            (work / 'm.alc').write_text(DOCUMENTED)
            (work / 'price.alc').write_text('defmodule Price do\n  defstruct cents: 0\n\n  defmodule Tax do\n    def rate(), do: 20\n  end\n\n  def of(n), do: %Price{cents: n}\nend\n')
            (work / 'm_test.alc').write_text('defmodule MTest do\n  import "m.alc"\n  import "price.alc"\n\n  doctest M\n  doctest M.Inner\n\n  test "after" do\n    assert M.double(1) == 2\n  end\nend\n')

            def ran(name, *arguments):
                done = subprocess.run([str(alchem), 'test', *arguments, name], capture_output=True, text=True, cwd=work, env=env, timeout=600)
                assert 'E_COMPILE' not in done.stdout + done.stderr, (name, done)
                return done.returncode, (done.stdout + done.stderr).replace(str(work.resolve()) + '/', '')
            status, out = ran('m_test.alc', '-trace')
            names = [line.strip()[5:].split(' (')[0].rstrip(' .') for line in out.split('\n') if line.strip().startswith('test ')]
            assert status == 0 and f'{len(DOCUMENTED_TESTS)} tests, 0 failures' in out, out
            assert all(f'doctest {name}' in out for name in DOCUMENTED_TESTS if name != 'after'), out
            # In the file of the tests, and named in a folder below.
            (work / 'own_test.alc').write_text(DOCUMENTED + '\ndefmodule OwnTest do\n  import "price.alc"\n\n  doctest M\nend\n')
            (work / 'below').mkdir()
            (work / 'below/far_test.alc').write_text('defmodule FarTest do\n  import "../m.alc"\n  import "../price.alc"\n  import "near.alc"\n\n  doctest M\n\n  test "near" do\n    assert Near.one() == 1\n  end\nend\n')
            (work / 'below/near.alc').write_text('defmodule Near do\n  def one(), do: 1\nend\n')
            for name in ('own_test.alc', 'below/far_test.alc'):
                status, out = ran(name)
                assert status == 0 and f' {len(DOCUMENTED_TESTS) - 2 + (name != "own_test.alc")} tests, 0 failures'.strip() in out, (name, out)
            # The lines of the examples are not lines of the module's code.
            status, out = ran('m_test.alc', '-cover')
            unrun = next(i for i, line in enumerate(DOCUMENTED.split('\n'), 1) if 'def plain()' in line)
            assert status == 0 and f'm.alc: lines not run: {unrun}\n' in out and '100.0% | price.alc' in out, out
            # What is wrong is said where it is.
            for before, after, place in DOC_PLACES:
                assert DOCUMENTED.count(before) == 1, before
                changed = DOCUMENTED.replace(before, after)
                (work / 'm.alc').write_text(changed)
                line, text = next((i, text) for i, text in enumerate(changed.split('\n'), 1) if after.split('\n')[-1] in text)
                status, out = ran('m_test.alc')
                want = place.replace('LINE', str(line))
                assert status == 1 and want in out, (before, after, want, out)
            (work / 'm.alc').write_text(DOCUMENTED)
            # A module no import brings in, at the line that names it.
            (work / 'none_test.alc').write_text('defmodule NoneTest do\n  import "m.alc"\n\n  doctest Missing\nend\n')
            for command in ('test', 'check'):
                done = subprocess.run([str(alchem), command, 'none_test.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
                assert done.returncode == 1 and 'none_test.alc:4:3: doctest Missing: no imported module has that name' in done.stdout + done.stderr, done

        def doctests_elixir():
            # Elixir's prompt, iex>, is an example as alx> is, and so are
            # the examples of a module's @moduledoc, which make one test
            # named for the module. One that is not what it says fails at
            # its line, as any other: none is passed over without a word.
            work = base / 'work' / 'doctests_elixir'
            work.mkdir(parents=True)
            (work / 'calc.alc').write_text(DOCUMENTED_ELIXIR)
            (work / 'calc_test.alc').write_text('defmodule CalcTest do\n  import "calc.alc"\n\n  doctest Calc\n  doctest Calc.Half\n\n  test "after" do\n    assert Calc.add(1, 1) == 2\n  end\nend\n')

            def ran(*arguments):
                done = subprocess.run([str(alchem), 'test', *arguments, 'calc_test.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
                assert 'E_COMPILE' not in done.stdout + done.stderr, done
                return done.returncode, (done.stdout + done.stderr).replace(str(work.resolve()) + '/', '')
            status, out = ran('-trace')
            assert status == 0 and '6 tests, 0 failures' in out, out
            for name in ('doctest module Calc', 'doctest Calc.add/2', 'doctest Calc.twice/1', 'doctest module Calc.Half', 'doctest Calc.Half.of/1', 'after'):
                assert f'test {name} (' in out, (name, out)
            for before, after, place in (
                    ('iex> Calc.add(2, 2)\n      4', 'iex> Calc.add(2, 2)\n      5', 'calc.alc:LINE:4: assertion failed'),
                    ('iex> Calc.add(1, 2)\n      3', 'iex> Calc.add(1, 2)\n      4', 'calc.alc:LINE:4: assertion failed'),
                    ('iex> Calc.add(1, 2)\n      ...> |> Calc.twice()\n      ...> |> Calc.twice()\n      12', 'iex> Calc.add(1, 2)\n      ...> |> Calc.twice()\n      ...> |> Calc.twice()\n      13', 'calc.alc:LINE:4: assertion failed'),
                    ('alx> Calc.twice(0)\n      0', 'alx> Calc.twice(0)\n      1', 'calc.alc:LINE:4: assertion failed'),
                    ('iex> Calc.Half.of(8)\n        4', 'iex> Calc.Half.of(8)\n        5', 'calc.alc:LINE:6: assertion failed')):
                assert DOCUMENTED_ELIXIR.count(before) == 1, before
                changed = DOCUMENTED_ELIXIR.replace(before, after)
                (work / 'calc.alc').write_text(changed)
                # (An example is placed at the line of its prompt.)
                line = changed[:changed.index(after)].count('\n') + 1
                status, out = ran()
                assert status == 1 and '6 tests, 1 failure' in out and place.replace('LINE', str(line)) in out, (before, place, line, out)

        def crlf_sources():
            # A source whose lines end in \r\n, as an editor on Windows
            # writes one, reads as Elixir reads it: \r\n ends a line, and
            # a string, a heredoc and a sigil keep theirs. What is printed,
            # and the line of what fails, are what Elixir 1.20.5 gives for
            # the same bytes run as a script.
            def written(name, text):
                (work / name).parent.mkdir(parents=True, exist_ok=True)
                (work / name).write_bytes(text.replace('\n', '\r\n').encode())
            def ran(arguments):
                done = subprocess.run([str(alchem)] + arguments, capture_output=True, cwd=work, env=env, timeout=600)
                return done.returncode, done.stdout.decode(), done.stderr.decode().replace(str(work) + '/', '')
            work = base / 'work' / 'crlf'
            module = ('defmodule N do\n  def doc do\n    """\n    one\n    two\n    """\n  end\n  def text do\n    "a\nb"\n  end\n'
                      '  def main do\n    IO.inspect(doc())\n    IO.inspect(text())\n    IO.inspect(byte_size(~s(x\ny)))\n    # a comment\n'
                      '    x = [1,\n      2]\n    IO.inspect(x)\n  end\nend\n')
            written('n.alc', module)
            written('n.exs', module + '\nN.main()\n')
            printed = '"one\\r\\ntwo\\r\\n"\n"a\\r\\nb"\n4\n[1, 2]\n'
            for arguments in (['run', 'n.alc'], ['n.exs']):
                assert ran(arguments) == (0, printed, ''), (arguments, ran(arguments))
            # Within a literal: a line continued with a backslash, an
            # interpolation and a word list over two lines (the \r\n is
            # code's or between words), and ~S, which keeps it.
            strings = ('defmodule K do\n  def main do\n    IO.inspect("a\\\nb")\n    IO.inspect("x #{1 +\n      2} y")\n'
                       '    IO.inspect(~w(a\n      b c))\n    IO.inspect(~S(p\nq))\n  end\nend\n')
            written('k.alc', strings)
            written('k.exs', strings + '\nK.main()\n')
            for arguments in (['run', 'k.alc'], ['k.exs']):
                assert ran(arguments) == (0, '"ab"\n"x 3 y"\n["a", "b", "c"]\n"p\\r\\nq"\n', ''), (arguments, ran(arguments))
            # A file it imports, a script of statements, a module of tests,
            # the place of what the checker says and of what fails.
            written('lib/lib.alc', 'defmodule Lib do\n  def twice(n) do\n    n * 2\n  end\nend\n')
            written('m.alc', 'defmodule Main do\n  import "lib/lib.alc"\n  def main() do\n    IO.inspect(Lib.twice(2))\n  end\nend\n')
            assert ran(['run', 'm.alc']) == (0, '4\n', ''), ran(['run', 'm.alc'])
            written('s.exs', 'defmodule S do\n  def twice(n) do\n    n * 2\n  end\nend\nx = S.twice(2)\nIO.inspect(x)\n')
            assert ran(['s.exs']) == (0, '4\n', ''), ran(['s.exs'])
            written('t_test.alc', 'defmodule TTest do\n  test "adds" do\n    assert 1 + 1 == 2\n  end\nend\n')
            tested = ran(['test', 't_test.alc'])
            assert tested[0] == 0 and '1 test, 0 failures' in tested[1], tested
            written('e.alc', 'defmodule E do\n  def main do\n    x = [1, fn -> 2 end]\n    IO.inspect(x)\n  end\nend\n')
            refused = ran(['run', 'e.alc'])
            assert refused[0] != 0 and 'e.alc:3:13: expected integer, found fn[integer]' in refused[1] + refused[2], refused
            written('f.alc', 'defmodule F do\n  def main do\n    IO.puts("a")\n    {:ok, v} = {:error, 1}\n    IO.inspect(v)\n  end\nend\n')
            failed = ran(['run', 'f.alc'])
            assert failed[0] != 0 and failed[1] == 'a\n' and 'f.alc:4:5: no match of right hand side value' in failed[2] and 'at F.main (f.alc:4)' in failed[2], failed

        def ordered_variables():
            # A parameter no clause types, given values of several types,
            # whose values the body orders has an order made for the type
            # each call gives (tests/elixir/ordered_parameters). A call that
            # gives it a type without one (a map, a struct, a function) is
            # refused where it stands; a type variable the program writes
            # has an order where its name starts with ord, and one that
            # does not is told so, where the order is asked of it and where
            # it is given to a function that asks. What the written form
            # prints is what Elixir 1.20.5 prints for the same functions
            # without their types.
            def ran(arguments):
                done = subprocess.run([str(alchem)] + arguments, capture_output=True, text=True, cwd=work, env=env, timeout=600)
                return done.returncode, done.stdout, (done.stdout + done.stderr).replace(str(work) + '/', '')
            work = base / 'work' / 'ordered'
            work.mkdir(parents=True)
            needs = ' needs values with an order (integers, floats, strings, booleans, or tuples and lists of them), which '
            head = 'defmodule Pick do\n  def big(a, b), do: max(a, b)\nend\nIO.inspect(Pick.big(3, 7))\nIO.inspect(Pick.big("pear", "apple"))\n'
            for name, last, said in [('map.exs', 'IO.inspect(Pick.big(%{a: 1}, %{a: 2}))\n', 'map.exs:6:12: big' + needs + 'map[atom,integer] does not have'),
                                     ('fn.exs', 'IO.inspect(Pick.big(fn -> 1 end, fn -> 2 end))\n', 'fn.exs:6:21: a function is not expected here')]:
                (work / name).write_text(head + last)
                refused = ran([name])
                assert refused[0] != 0 and refused[1] == '' and said in refused[2], (name, refused)
            (work / 'struct.exs').write_text('defmodule P do\n  defstruct [:x]\nend\ndefmodule Pick do\n  def big(a, b), do: if(a >= b, do: a, else: b)\n  def run do\n'
                                             '    IO.inspect(big(3, 7))\n    IO.inspect(big("pear", "apple"))\n    IO.inspect(big(%P{x: 1}, %P{x: 2}))\n  end\nend\nPick.run()\n')
            refused = ran(['struct.exs'])
            assert refused[0] != 0 and refused[1] == '' and 'struct.exs:9:16: big' + needs + 'P.P does not have' in refused[2], refused
            (work / 'written.alc').write_text('defmodule Written do\n  def big(a: ord, b: ord): ord do\n    if a > b do a else b end\n  end\n'
                                              '  def most(items: list[ord_item]): ord_item do Enum.max(items) end\n  def top(a: ord, b: ord, c: ord): ord do big(big(a, b), c) end\n'
                                              '  def main() do\n    IO.inspect(big(3, 7))\n    IO.inspect(big("x", "y"))\n    IO.inspect(big({1, 2.5}, {1, 0.5}))\n'
                                              '    IO.inspect(most([3, 9, 4]))\n    IO.inspect(most(["kiwi", "fig"]))\n    IO.inspect(top(3, 9, 7))\n    IO.inspect(top("b", "c", "a"))\n  end\nend\n')
            assert ran(['run', 'written.alc'])[:2] == (0, '7\n"y"\n{1, 2.5}\n9\n"kiwi"\n9\n"c"\n'), ran(['run', 'written.alc'])
            named = '; a type variable has an order where its name starts with ord: name it ord_t'
            (work / 'plain.alc').write_text('defmodule Plain do\n  def big(a: t, b: t): t do\n    if a > b do a else b end\n  end\n'
                                            '  def main() do\n    IO.inspect(big(3, 7))\n    IO.inspect(big("x", "y"))\n  end\nend\n')
            refused = ran(['run', 'plain.alc'])
            assert refused[0] != 0 and refused[1] == '' and 'plain.alc:3:10: ordering requires values with an order, found t' + named in refused[2], refused
            (work / 'given.alc').write_text('defmodule Given do\n  def big(a, b) do max(a, b) end\n  def wrap(x: t, y: t): t do big(x, y) end\n'
                                            '  def main() do\n    IO.inspect(big(3, 7))\n    IO.inspect(big("x", "y"))\n    IO.inspect(wrap(1, 2))\n    IO.inspect(wrap("a", "b"))\n  end\nend\n')
            refused = ran(['run', 'given.alc'])
            assert refused[0] != 0 and refused[1] == '' and 'given.alc:3:30: big' + needs + 't does not have' + named in refused[2], refused

        def placed_modules():
            # What is said of a module stands where it is in its file,
            # whatever stands before it there: a module within another (read
            # as one of its own after it), a function that gives values of
            # several shapes (whose union is written into its module), a
            # rescued struct, and a for that makes modules. Each line that
            # is to be named says so, # HERE, in the file of the tests and in
            # one they import, in a failing test and in what is refused.
            work = base / 'work' / 'placed_modules'
            work.mkdir(parents=True)
            before = {
                'within': 'defmodule Shop do\n  def one(), do: 1\n\n  defmodule Item do\n    def two() do\n      2\n    end\n\n    def held(x) do\n      assert x == 7 # INNER\n    end\n  end\n\n  def last() do\n    3\n  end\nend\n\n',
                'two_within': 'defmodule Shop do\n  defmodule Item do\n    def two(), do: 2\n  end\n\n  def one(), do: Item.two() - 1\n\n  defmodule Box do\n    def held(x) do\n      assert x == 7 # INNER\n    end\n  end\nend\n\n',
                'shapes': 'defmodule Shop do\n  def pick(n) do\n    if n > 1 do\n      {:big, n}\n    else\n      if n > 0, do: :one, else: {:neg, "x", n}\n    end\n  end\n\n  def one(), do: (if pick(1) == :one, do: 1, else: 0)\nend\n\n',
                'list': 'defmodule Shop do\n  def all(), do: [{:a, 1}, :b, {:c, "x"}]\n  def one(), do: length(all()) - 2\nend\n\n',
                'both': 'defmodule Shop do\n  defmodule Item do\n    def all(), do: [{:a, 1}, :b, {:c, "x"}]\n\n    def held(x) do\n      assert x == 7 # INNER\n    end\n  end\n\n  def pick(n) do\n    if n > 1, do: {:big, n}, else: :one\n  end\n\n  def one(), do: (if pick(1) == :one, do: 1, else: 0)\nend\n\n',
                'made': 'for name <- [First, Second] do\n  defmodule name do\n    def held(x) do\n      assert x == 7 # INNER\n    end\n  end\nend\n\ndefmodule Shop do\n  def one(), do: 1\nend\n\n'}
            # (A server whose callbacks have no types: the checker writes them in.)
            before['server'] = before['within'] + 'defmodule Count do\n  use GenServer\n\n  def start(), do: GenServer.start_link(__MODULE__, 0, name: __MODULE__)\n  def init(n), do: {:ok, n}\n  def handle_call(:get, _from, n), do: {:reply, n, n}\n  def handle_cast({:add, k}, n), do: {:noreply, n + k}\n\n  def held(x) do\n    {:ok, _} = start()\n    GenServer.cast(__MODULE__, {:add, x})\n    assert GenServer.call(__MODULE__, :get) == x + 1 # SERVED\n  end\nend\n\n'
            inner = {'within': 'Shop.Item', 'two_within': 'Shop.Box', 'both': 'Shop.Item', 'made': 'Second', 'server': 'Shop.Item'}
            tests = 'defmodule {name}Test do\n{imported}  test "one" do\n    assert Shop.one() == 2 # HERE\n  end\n{held}end\n'

            def line_of(text, mark):
                return next(i for i, line in enumerate(text.split('\n'), 1) if mark in line)

            def said(name, command, *files):
                done = subprocess.run([str(alchem), command, name], capture_output=True, text=True, cwd=work, env=env, timeout=600)
                assert 'E_COMPILE' not in done.stdout + done.stderr and done.returncode == 1, (name, command, done)
                return (done.stdout + done.stderr).replace(str(work.resolve()) + '/', '')

            def one(kind):
                held = f'  test "held" do\n    {inner[kind]}.held(1) # CALLED\n  end\n' if kind in inner else ''
                module = tests.format(name=kind.capitalize().replace('_', ''), imported='', held=held)
                # In one file, then with the modules imported.
                own = f'{kind}_test.alc'
                (work / own).write_text(before[kind] + module)
                (work / f'{kind}.alc').write_text(before[kind])
                apart = f'{kind}_apart_test.alc'
                (work / apart).write_text(tests.format(name='Apart', imported=f'  import "{kind}.alc"\n\n', held=held))
                for name, library in ((own, own), (apart, f'{kind}.alc')):
                    text = (work / name).read_text()
                    out = said(name, 'test')
                    here = line_of(text, '# HERE')
                    assert f'{name}:{here - 1}\n     {name}:{here}:5: assertion failed' in out and f'at test one ({name}:{here})' in out, (name, out)
                    if held:
                        within, called = line_of((work / library).read_text(), '# INNER'), line_of(text, '# CALLED')
                        assert f'     {library}:{within}:7: assertion failed' in out and f'({library}:{within})' in out and f'at test held ({name}:{called})' in out, (name, out)
                    # What the checker refuses, in the test and in the module within.
                    (work / name).write_text(text.replace('Shop.one() == 2', 'Shop.one() == two'))
                    assert f'{name}:{here}:26: undefined binding two' in said(name, 'check'), (name, said(name, 'check'))
                    (work / name).write_text(text)
                    if held:
                        whole = (work / library).read_text()
                        (work / library).write_text(whole.replace('assert x == 7', 'assert x == six'))
                        assert f'{library}:{within}:19: undefined binding six' in said(name, 'test'), (name, said(name, 'test'))
                        (work / library).write_text(whole)
            with ThreadPoolExecutor(threads.count()) as pool:
                list(pool.map(one, before))
            # A failure in the server's own module, after one within another.
            for name, library, imported in (('served_test.alc', 'served_test.alc', ''), ('served_apart_test.alc', 'server.alc', '  import "server.alc"\n\n')):
                (work / name).write_text((before['server'] if name == library else '') + f'defmodule ServedTest do\n{imported}  test "served" do\n    Count.held(1)\n  end\nend\n')
                place = f'{library}:{line_of(before["server"], "# SERVED")}'
                assert f'     {place}:5: assertion failed' in said(name, 'test'), (name, said(name, 'test'))
            # A script's statements after its modules, as Elixir says them.
            (work / 'placed.exs').write_text(before['both'] + 'IO.inspect(Shop.one())\nraise "here" # HERE\n')
            done = subprocess.run([str(alchem), 'placed.exs'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
            here = line_of((work / 'placed.exs').read_text(), '# HERE')
            assert (done.returncode, done.stdout) == (1, '1\n') and f'placed.exs:{here}:1: here\n' in done.stderr and f'placed.exs:{here})' in done.stderr, done

        def written_keys():
            # A record's key that is no name is written by inspect and
            # JSON.encode! as Elixir writes it ("a b": 1, Ab: 2.5, do: "d",
            # "a\"b": [1]; {"a b":1}), in the order the map wrote its keys
            # (Elixir's is the order its VM made the atoms, a documented
            # difference; tests/elixir/record_quoted_keys reads the fields).
            source = ('defmodule M do\n  def main() do\n    m = %{c: "x", "a b": 1}\n    IO.inspect(%{m | "a b": 2})\n    IO.puts(JSON.encode!(m))\n'
                      '    o = %{"1x": :one, Ab: 2.5, do: "d", "a\\"b": [1], ok?: true}\n    IO.inspect(o)\n    IO.puts(JSON.encode!(o))\n  end\nend\n')
            _, done = program('written_keys', source, ['run'], None)
            expected = '%{c: "x", "a b": 2}\n{"c":"x","a b":1}\n%{"1x": :one, Ab: 2.5, do: "d", "a\\"b": [1], ok?: true}\n{"1x":"one","Ab":2.5,"do":"d","a\\"b":[1],"ok?":true}\n'
            assert (done.returncode, done.stdout, done.stderr) == (0, expected, ''), done

        def flunk_marks():
            # A flunk's mark (Kernel.flunk) is the test's own: a later test
            # whose runtime failure has the flunk's text fails as that
            # failure, whichever order the seed gives the two tests.
            work = base / 'work' / 'flunk_marks'
            work.mkdir(parents=True)
            (work / 'flunk_mark_test.alc').write_text(FLUNK_MARK)
            for seed in range(1, 7):
                done = subprocess.run([str(alchem), 'test', '-seed', str(seed), 'flunk_mark_test.alc'], capture_output=True, text=True, cwd=work, env=env, timeout=600)
                assert done.returncode == 0 and re.search(r'^2 tests, 0 failures$', done.stdout, re.M), (seed, done.stdout[-1500:], done.stderr[-500:])

        def regexes():
            _, done = program('regexes', REGEXES, ['run'], None)
            assert (done.returncode, done.stdout, done.stderr) == (0, 'true\n"x+"\ntrue\n"y"\n"z"\n["a", "b"]\n', ''), done

        # The test files, in parts of about the same size, each part one
        # `alchem test` (which runs its files one after another).
        files = sorted((ROOT / 'tests/fixtures').glob('*'), key=lambda f: -f.stat().st_size)
        parts = [[] for _ in range(max(1, min(8, threads.count())))]
        sizes = [0] * len(parts)
        for path in files:
            i = sizes.index(min(sizes))
            parts[i].append(path)
            sizes[i] += path.stat().st_size

        def tests(i, released=False):
            where = base / ('released' if released else 'fixtures') / f'part{i}'
            where.mkdir(parents=True)
            for path in parts[i]:
                shutil.copy(path, where / path.name)
            runner, given = (alchem, env) if released else suites()
            # Each part's alchem test takes its share of the threads, as
            # alchem test would otherwise run a file per processor in each.
            done = subprocess.run([str(runner), 'test', '-jobs', str(max(1, threads.count() // len(parts))), f'{where.parent.name}/part{i}'], capture_output=True, text=True, cwd=base, env=given, timeout=1800)
            counted = re.search(r'^(\d+) tests, 0 failures$', done.stdout, re.M)
            assert done.returncode == 0 and counted, (done.returncode, done.stdout[-3000:], done.stderr[-1000:])
            return int(counted.group(1))

        def kv():
            # The key-value server example, which imports its modules: its
            # programs are accepted.
            shutil.copytree(REPOSITORY / 'examples/kv', base / 'kv')
            for name in ('main.alc', 'client.alc'):
                done = subprocess.run([str(alchem), 'check', name], capture_output=True, text=True, cwd=base / 'kv', env=env, timeout=600)
                assert done.returncode == 0, (name, done.stdout + done.stderr)

        def kv_tests():
            # And its tests pass.
            shutil.copytree(REPOSITORY / 'examples/kv', base / 'kv-tests')
            runner, given = suites()
            done = subprocess.run([str(runner), 'test', '-jobs', str(threads.count()), 'test'], capture_output=True, text=True, cwd=base / 'kv-tests', env=given, timeout=1800)
            assert done.returncode == 0 and re.search(r'^\d+ tests, 0 failures$', done.stdout, re.M), (done.returncode, done.stdout[-3000:], done.stderr[-1000:])

        def failing():
            # A test that fails, run with the alchem that counts: what is
            # told of a failure is the library's work too (Testing._report,
            # Testing._indented), and no test that passes runs it.
            where = base / 'failing'
            where.mkdir()
            (where / 'failing_test.alc').write_text('defmodule FailingTest do\n  test "one fails" do\n    assert 1 + 1 == 3\n  end\n\n  test "one passes" do\n    assert 1 + 1 == 2\n  end\nend\n')
            runner, given = suites()
            done = subprocess.run([str(runner), 'test', 'failing_test.alc'], capture_output=True, text=True, cwd=where, env=given, timeout=600)
            told = '\n  1) test one fails (FailingTest)\n     failing_test.alc:2\n     failing_test.alc:3:5: assertion failed\n          code:  1 + 1 == 3\n          left:  2\n          right: 3\n       at test one fails (failing_test.alc:3)\n\n'
            assert done.returncode == 1 and told in done.stdout and re.search(r'^2 tests, 1 failure$', done.stdout, re.M), (done.returncode, done.stdout[-3000:], done.stderr[-1000:])

        def programs():
            shutil.copytree(ROOT / 'tests/programs', base / 'programs')
            runner, given = suites()
            done = subprocess.run([str(runner), 'test', '-jobs', str(threads.count()), 'programs'], capture_output=True, text=True, cwd=base, env=given, timeout=1800)
            passed = done.stdout.count('PASS ')
            assert done.returncode == 0 and passed == len(list((ROOT / 'tests/programs').glob('*.alc'))), (done.returncode, done.stdout[-3000:], done.stderr[-1000:])
            return passed

        def elixir(released=False):
            # The programs of tests/elixir print what Elixir prints for them
            # (harness/elixir_programs.py), run here with the alchem that
            # counts, so that what they call counts too; in the nightly and
            # requested runs with alchem as it is released as well.
            runner, given = (alchem, env) if released else suites()
            failed = elixir_programs.compared(runner, base / ('released' if released else 'counted'), given)
            assert not failed, failed

        def gated():
            # The gates whose programs reach what the suites cannot
            # (library_coverage.gates: nodes, tls, native_functions), run
            # here, once, with the counting compiler and alchem.
            if counts:
                runner, alone, _ = made.result()
                return library_coverage.gates(compiler, runner, alone, base, hits)
            return library_coverage.gates(compiler, alchem, compiler, base, None)

        # The programs of tests/elixir are compared where this is the gate
        # suites (scripts/verify-quick.py), not in the macOS run of both;
        # so are the gates of library_coverage.gates run.
        compares = part == 'suites'
        ran = [(lambda i=i: tests(i)) for i in range(len(parts))] + [programs, kv_tests, failing] + ([elixir] if compares else [])
        ran += [(lambda i=i: tests(i, True)) for i in range(len(parts) if counts and every else 0)]
        ran += [lambda: elixir(True)] if compares and counts and every else []
        checked = [(lambda path=path: check(path)) for path in alone]
        checked += [references, held, kept, kept_guards, kept_fitting, kept_functions, kept_forms, kept_docs, kept_texts, kept_spelled, kept_typed, kept_with, settled, kept_keyword_blocks, refused_logic, refused_keys, refused_tested, refused_dotted, refused_silent, refused_not_lists, refused_indexed, refused_big, kept_nil, refused_atom_names, refused_shared, refused_builtins, refused_raised, refused_fetch_mixed, refused_with_left, refused_fetch_apart, together, regexes, flunk_marks, fetched, kv, written_keys]
        checked += [refused_tuples]
        checked += [refused_apart, refused_both_empty, refused_option_atoms, refused_defaults, refused_calendar]
        checked += [refused_unwritten, refused_signed, refused_asked, refused_scripts, refused_doctested, refused_unnamed, imports_within, refused_requires, said_as_json, checked_directories, refused_callers, doctests, doctests_elixir, placed_modules, crlf_sources, ordered_variables]

        # alchem fmt over the repository's own programs
        # (harness/formatted.py): each formatted in one pass that --check
        # accepts, and those of tests/elixir run formatted. A sample of
        # both here: the job "Formatter round trips" checks them all.
        def formats(job):
            failed = job()
            assert not failed, failed
        checked += [(lambda job=job: formats(job)) for job in formatted.jobs(alchem, base, env)]
        # Checked in the order of the text before: the programs checked, the
        # references and the programs formatted and run, then the tests,
        # the programs and kv's tests.
        jobs = (checked if part != 'suites' else []) + (ran if part != 'checks' else [])
        # The gates' programs start at once, beside the suites, not behind
        # them in the pool: they wait on one another's programs more than
        # they work.
        gating = ThreadPoolExecutor(1) if compares else None
        gates_ran = gating.submit(gated) if compares else None
        with ThreadPoolExecutor(threads.count()) as pool:
            results = threads.ordered(pool, jobs, list(range(len(jobs))))
        passed_over = 0
        if compares:
            passed_over = gates_ran.result()
            gating.shutdown()
        making.shutdown()
        said = []
        if part != 'suites':
            said.append(f'{len(alone)} programs are accepted, {len(REFERENCES)} builtins are referred to')
            said.append(formatted.said())
        if part != 'checks':
            results = results[len(jobs) - len(ran):]
            counted = sum(results[:len(parts)])
            assert counted >= TESTS, (counted, TESTS)
            said.insert(0, f'{counted} tests pass, {results[len(parts)]} programs give what they should' + ('; ' + elixir_programs.said() if compares else ''))
            if counts:
                total, ran_functions, modules = library_coverage.measured(hits, made.result()[2])
                said.append(library_coverage.held(total, ran_functions, modules, passed_over=passed_over))
                if os.environ.get('ALCHEM_COVERAGE_TABLE'):
                    for module, (count, run, names) in sorted(modules.items()):
                        print(f'{run * 1000 // count:5} {run:4}/{count:<4} {module}: ' + ' '.join(names))
    print(f'fixtures: ' + '; '.join(said))


if __name__ == '__main__':
    import sys
    verify(Path(sys.argv[1]).resolve())
