defmodule Shapes do
  @moduledoc "@spec, a function head of defaults, import and require, as Elixir writes them."
  require Logger
  import ExUnit.Assertions, only: [assert: 1]

  @spec double(integer) :: integer
  def double(n), do: n * 2

  @spec greet(String.t(), integer) :: String.t()
  def greet(name, times) do
    String.duplicate(name, times)
  end

  @spec size(:small | :large) :: integer
  def size(:small), do: 1
  def size(:large), do: 10

  @spec pairs([integer]) ::
          [{integer, integer}]
  def pairs(xs), do: Enum.map(xs, fn x -> {x, x} end)

  def total(list, start \\ 0)
  def total([], acc), do: acc
  def total([x | rest], acc), do: total(rest, acc + x)

  def label(name, greeting \\ "hi", mark \\ :bang, n \\ -1, extra \\ [1, 2])
  def label("", greeting, _mark, _n, _extra), do: greeting
  def label(name, greeting, mark, n, extra), do: "#{greeting}, #{name} #{mark} #{n} #{length(extra)}"

  def unit(), do: {}

  def main() do
    IO.inspect(double(21))
    IO.inspect(greet("ab", 2))
    IO.inspect(size(:large) + size(:small))
    IO.inspect(pairs([1, 2]))
    IO.inspect(total([1, 2, 3]))
    IO.inspect(total([1, 2], 10))
    IO.puts(label("ada"))
    IO.puts(label(""))
    IO.puts(label("bo", "yo", :q, 3, []))
    IO.inspect(tuple_size({1, "a", :b}))
    IO.inspect(tuple_size(unit()))
    IO.inspect(unit() == {})
    assert(double(2) == 4)
    IO.puts("done")
  end
end

Shapes.main()
