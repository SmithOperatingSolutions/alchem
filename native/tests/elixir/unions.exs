defmodule Unions do
  @type wait :: non_neg_integer | :infinity
  @type reason :: atom | String.t() | {:shutdown, reason}
  @type value :: integer | String.t() | {:pair, integer, integer}

  def describe(wait) do
    case wait do
      :infinity -> "forever"
      n when is_integer(n) -> "#{n} ms"
    end
  end

  def explain(reason) do
    case reason do
      {:shutdown, inner} -> "shutdown because " <> explain(inner)
      text when is_binary(text) -> "said " <> text
      name when is_atom(name) -> "named #{name}"
    end
  end

  def double(value) do
    case value do
      n when is_integer(n) -> n * 2
      text when is_binary(text) -> String.length(text) * 2
      {:pair, a, b} -> (a + b) * 2
    end
  end

  def longest(waits) do
    Enum.reduce(waits, 0, fn wait, most ->
      case wait do
        :infinity -> most
        n when is_integer(n) -> max(n, most)
      end
    end)
  end

  def main do
    waits = [5, :infinity, 250]
    IO.inspect(waits)
    Enum.each(waits, fn wait -> IO.puts(describe(wait)) end)
    IO.inspect(longest(waits))
    reasons = [:normal, "disk full", {:shutdown, :closed}, {:shutdown, {:shutdown, "nested"}}]
    IO.inspect(reasons)
    Enum.each(reasons, fn reason -> IO.puts(explain(reason)) end)
    values = [3, "abc", {:pair, 1, 2}]
    IO.inspect(Enum.map(values, &double/1))
    first = 5
    IO.inspect({first == 5, first == :infinity})
    IO.inspect(%{"short" => 10, "never" => :infinity})
  end
end

Unions.main()
