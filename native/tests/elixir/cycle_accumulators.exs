defmodule CycleAccumulators do
  @moduledoc "Accumulators that start empty or nil in functions that end in calls of each other, and what a @spec says where inference does not."

  # A tree a parser makes: its type is written, and each @spec names it.
  @type tree :: {:list, integer(), list(tree())} | {:leaf, integer(), boolean()}

  # One that starts nil: in one function, passed through another, and two.
  def most([], best), do: best
  def most([h | t], nil), do: most(t, h)
  def most([h | t], best) when h > best, do: most(t, h)
  def most([_ | t], best), do: most(t, best)

  def top([], b), do: b
  def top([h | t], b), do: top(t, h, b)
  defp top(t, h, nil), do: top(t, h)
  defp top(t, h, b), do: top(t, max(h, b))

  def range([], low, high), do: {low, high}
  def range([h | t], nil, nil), do: range(t, h, h)
  def range([h | t], low, high), do: range(t, min(h, low), max(h, high))

  # Functions, and values of several types, put onto a list by two.
  def adders([], fs), do: fs
  def adders([h | t], fs), do: more(t, [fn x -> x + h end | fs])
  def more([h | t], fs) when h > 5, do: adders(t, [&(&1 * h) | fs])
  def more(l, fs), do: adders(l, fs)

  def mixed([], acc), do: Enum.reverse(acc)
  def mixed([h | t], acc) when h > 2, do: mixed(t, [{:big, h} | acc])
  def mixed([h | t], acc), do: named(t, [h | acc])
  def named([h | t], acc), do: mixed(t, ["#{h}" | acc])
  def named([], acc), do: mixed([], acc)

  # Plain values of several types, each tested as it is.
  def flags(l), do: Enum.map(l, fn x -> if x, do: 1, else: 0 end)

  # A list written of numbers and atoms, read by functions that end in calls
  # of each other.
  @spec expr([atom() | integer()]) :: {integer(), [atom() | integer()]}
  def expr(ts) do
    {l, r} = term(ts)
    rest(l, r)
  end

  defp rest(l, [:+ | t]) do
    {r, u} = term(t)
    rest(l + r, u)
  end

  defp rest(l, ts), do: {l, ts}

  defp term([:open | t]) do
    {v, [:close | u]} = expr(t)
    {v, u}
  end

  defp term([n | t]) when is_integer(n), do: {n, t}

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
    IO.inspect({most([], nil), most([3, 9, 2], nil), top([], nil), top([3, 9, 2], nil)})
    IO.inspect({range([], nil, nil), range([4, 1, 6], nil, nil)})
    IO.inspect(Enum.map(adders([1, 2, 7], []), fn f -> f.(100) end))
    IO.inspect(mixed([1, 2, 3, 1], []))
    IO.inspect(flags([1, "a", false, :b, 0]))
    IO.inspect(expr([1, :+, :open, 2, :+, 3, :close]))
    IO.inspect(parse(~c"7"))
    IO.inspect(parse(~c"[[],[6,2]]"))
    IO.inspect(parse(~c"[1,x"))
    IO.inspect({pick(%{a: 1}, &(&1 + 1), [:b, :a]), pick(%{}, & &1, [:b])})
    IO.inspect({nth(0), nth(2), nth(2, ["a", "b"]), total([1, 2.5])})
  end
end

CycleAccumulators.main()
