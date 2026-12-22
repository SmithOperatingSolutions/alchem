defmodule CycleAccumulators do
  @moduledoc "Accumulators that start empty or nil in functions that end in calls of each other, and what a @spec says where inference does not."

  # A tree a parser makes: its type is written, and each @spec names it.
  @type tree :: {:list, integer(), list(tree())} | {:leaf, integer(), boolean()}

  # A charlist read by two functions, a quote a character's code.
  def scan([], acc, _), do: Enum.reverse(acc)
  def scan([?" | t], acc, _), do: str(t, acc, [])
  def scan([h | t], acc, p), do: scan(t, [h | acc], p)

  def str([?" | t], acc, s), do: scan(t, [length(s) | acc], s)
  def str([h | t], acc, s), do: str(t, acc, [h | s])
  def str([], acc, _), do: scan([], acc, [])

  # Tokens of several shapes put onto one list.
  def lex([], acc), do: {:ok, Enum.reverse(acc)}
  def lex([c | t], acc) when c in ?0..?9, do: number(t, c - ?0, acc)
  def lex([?( | t], acc), do: lex(t, [:open | acc])
  def lex([?} | _], _), do: {:error, "a brace"}
  def lex([c | t], acc), do: lex(t, [{:name, <<c>>} | acc])

  def number([c | t], n, acc) when c in ?0..?9, do: number(t, n * 10 + c - ?0, acc)
  def number(t, n, acc), do: lex(t, [{:number, n, n > 9} | acc])

  # A map, a set and the last value seen, each only passed on by one of them.
  def odd([], seen, set, last), do: {seen, MapSet.size(set), last}
  def odd([h | t], seen, set, last), do: even(t, seen, MapSet.put(set, h), last)

  def even([], seen, set, last), do: odd([], seen, set, last)
  def even([h | t], seen, set, _), do: odd(t, Map.update(seen, h, 1, &(&1 + 1)), set, h)

  # Rows of fields, one list put onto another.
  def field("", cur, row, rows), do: Enum.reverse([Enum.reverse([cur | row]) | rows])
  def field("," <> t, cur, row, rows), do: field(t, "", [cur | row], rows)
  def field("\n" <> t, cur, row, rows), do: field(t, "", [], [Enum.reverse([cur | row]) | rows])
  def field("\"" <> t, cur, row, rows), do: quoted(t, cur, row, rows)
  def field(<<c, t::binary>>, cur, row, rows), do: field(t, cur <> <<c>>, row, rows)

  def quoted("\"" <> t, cur, row, rows), do: field(t, cur, row, rows)
  def quoted(<<c, t::binary>>, cur, row, rows), do: quoted(t, cur <> <<c>>, row, rows)

  @spec parse(charlist()) :: {:ok, tree(), charlist()} | {:error, String.t()}
  def parse([?[ | t]), do: items(t, [])
  def parse([c | t]) when c in ?0..?9, do: {:ok, {:leaf, c - ?0, c > ?4}, t}
  def parse(s), do: {:error, "at " <> List.to_string(s)}
  @spec items(charlist(), acc :: [tree()]) ::
          {:ok, tree(), charlist()} | {:error, String.t()}
  defp items([?] | t], acc), do: {:ok, {:list, length(acc), Enum.reverse(acc)}, t}
  defp items([?, | t], acc), do: items(t, acc)

  defp items(s, acc) do
    case parse(s) do
      {:ok, v, t} -> items(t, [v | acc])
      {:error, e} -> {:error, e}
    end
  end

  @spec pick(%{atom() => integer()}, (integer() -> integer()), [atom()]) :: integer() | nil
  def pick(_, _, []), do: nil

  def pick(m, f, [k | t]) do
    if Map.has_key?(m, k), do: f.(m[k]), else: pick(m, f, t)
  end

  @spec nth(integer(), [String.t()]) :: String.t() | nil
  def nth(n, xs \\ [])
  def nth(0, _), do: nil
  def nth(n, xs), do: Enum.at(xs, n - 1)

  @spec total([number()]) :: number()
  def total([]), do: 0
  def total([h | t]), do: h + total(t)

  def main do
    IO.inspect(scan(~c"ab\"cde\"f", [], []))
    IO.inspect(lex(~c"a(12b3", []))
    IO.inspect(lex(~c"1}", []))
    IO.inspect(odd([1, 2, 3, 2, 5], %{}, MapSet.new(), nil))
    IO.inspect(odd([], %{}, MapSet.new(), nil))
    IO.inspect(field("a,b\n\"c,d\",e", "", [], []))
    IO.inspect(parse(~c"7"))
    IO.inspect(parse(~c"[[],[6,2]]"))
    IO.inspect(parse(~c"[1,x"))
    IO.inspect({pick(%{a: 1}, &(&1 + 1), [:b, :a]), pick(%{}, & &1, [:b])})
    IO.inspect({nth(0), nth(2), nth(2, ["a", "b"]), total([1, 2.5])})
  end
end

CycleAccumulators.main()
