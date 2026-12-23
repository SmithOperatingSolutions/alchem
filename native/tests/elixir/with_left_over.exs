defmodule WithLeftOver do
  # A with without an else gives what its clause does not take as it is:
  # :error or {:ok, value} of a fetch, the value or nil of what may be nil,
  # any other shape of a union.
  def key(n), do: if(n > 1, do: :b, else: :a)
  def got(m, k), do: Map.fetch(m, k)
  def num(1), do: 5
  def num(2), do: 6
  def num(_), do: :none
  def mix(1), do: {:ok, 1}
  def mix(2), do: "text"
  def mix(_), do: :stop
  def res(3), do: {:error, "three"}
  def res(n), do: {:ok, n}
  def text(n), do: Map.get(%{1 => "1", 2 => "2x"}, n, "z")

  # The functions that give {:ok, value} or :error, where the value and
  # :error are both plain ones: wherever the with stands.
  def fetches() do
    IO.inspect(with {:ok, v} <- Map.fetch(%{a: 1}, :b), do: v)
    IO.inspect(with {:ok, v} <- Map.fetch(%{a: 1}, :a), do: v)
    IO.inspect(with {:ok, v} <- Keyword.fetch([a: 1], :b), do: v)
    IO.inspect(with {:ok, v} <- Enum.fetch([1], 5), do: v)
    IO.inspect(with {:ok, v} <- System.fetch_env("ALCHEM_NOT_THERE"), do: v)
    IO.inspect(with {:ok, v} <- Base.decode16("zz"), do: v)
    IO.inspect(with {:ok, v} <- Base.decode64("YQ=="), do: v)
    IO.inspect(with {:ok, v} <- Base.url_decode64("!"), do: v)
    IO.inspect(with {:ok, v} <- Path.safe_relative("../../x"), do: v)
    IO.inspect(with {:ok, v} <- Version.parse("1.x"), do: v.major)
    IO.inspect(with {:ok, v} <- got(%{a: 1}, :b), do: v)
    IO.inspect(with {:ok, v} <- %{a: 1} |> Map.fetch(:b), do: v)
    IO.inspect(with {:ok, v} <- Map.fetch(%{1 => true}, 3), do: v)
  end

  def places(n) do
    r = with {:ok, v} <- Map.fetch(%{a: 7}, key(n)), do: v
    IO.inspect(r)
    IO.inspect(r == :error)
    IO.inspect({with({:ok, v} <- Map.fetch(%{a: 7}, key(n)), do: v), 1})
    IO.inspect([with({:ok, v} <- Map.fetch(%{a: 2000}, key(n)), do: v)])
    IO.puts("one line #{with {:ok, v} <- Map.fetch(%{a: 7}, key(n)), do: v}")
    IO.puts("a block #{with {:ok, _} <- Map.fetch(%{a: 7}, key(n)) do :x end} é")
    IO.puts("""
    lines #{with {:ok, v} <- Map.fetch(%{a: 7}, key(n)) do v end}
    """)
    IO.puts(~s(sigil #{with {:ok, v} <- Map.fetch(%{a: 7}, key(n)) do v end}))
    IO.inspect(Enum.map([:a, :b], fn k -> with {:ok, v} <- Map.fetch(%{a: 7}, k), do: v end))
    IO.inspect((with {:ok, v} <- Map.fetch(%{a: 7}, key(n)), do: v) || 3)

    case (with {:ok, v} <- Map.fetch(%{a: 7}, key(n)), do: v) do
      :error -> IO.puts("none")
      v -> IO.inspect(v)
    end

    s = if n > 1, do: (with {:ok, v} <- Map.fetch(%{a: 7}, key(n)), do: v), else: 0
    IO.inspect(s)
  end

  # As what a function gives, any shape.
  def over(n), do: with({:ok, v} when v > 1 <- Map.fetch(%{a: 1}, key(n)), do: v)
  def five(n), do: with({:ok, 5} <- Map.fetch(%{a: 1}, key(n)), do: "five")
  def missing(n), do: with(:error <- Map.fetch(%{a: 1}, key(n)), do: 0)
  def next(n), do: with({:ok, v} <- Map.fetch(%{a: 1}, key(n)), do: {:ok, v + 1})
  def listed(n), do: with({:ok, v} <- Map.fetch(%{1 => [1]}, n), do: v)
  def nothing(n), do: with({:ok, v} <- Map.fetch(%{1 => nil, 2 => 5}, n), do: v)
  def held(n), do: with({:ok, v} when v == 5 <- res(n), do: :five)

  # Of a value that may be nil, no fetch's.
  def struct_day(n), do: with(%Date{day: d} <- Map.get(%{1 => ~D[2024-01-02]}, n), do: d)
  def field(n), do: with(%{a: v} <- Map.get(%{1 => %{a: 1}, 2 => %{b: 2}}, n), do: v)
  def one(n), do: with(%{a: 1} <- Map.get(%{1 => %{a: 1}, 2 => %{a: 2}}, n), do: "one")
  def first(n), do: with(%{"a" => v} <- List.first(Enum.drop([%{"a" => 1}, %{"b" => 1}], n - 1)), do: v)
  def pair(n), do: with({a, b} <- Map.get(%{1 => {5, 6}}, n), do: a + b)
  def head(n), do: with([h | _] <- Map.get(%{1 => [5], 2 => []}, n), do: h)
  def tagged(n), do: with({:ok, v} <- Map.get(%{1 => {:ok, 5}, 2 => {:no, 6}}, n), do: v)
  def again(n), do: with(%{a: 1} <- Map.get(%{1 => %{a: 1}, 2 => %{a: 2}}, n), do: Map.get(%{1 => "one"}, n))

  def maybe(n) do
    IO.inspect(with 5 <- Enum.at([5, 6], n - 1), do: :five)
    IO.inspect(with "a" <- Map.get(%{1 => "a", 2 => "b"}, n), do: 1)
    IO.inspect(with nil <- Map.get(%{1 => 5}, n), do: 0)
    IO.inspect(with v when v != nil <- Map.get(%{1 => 5, 2 => 6}, n), do: v * 2)
    IO.inspect(with :none <- num(n), do: "q")
    IO.inspect(with x when is_integer(x) <- num(n), do: x * 2)
    IO.inspect(with {_, _} <- Float.parse(text(n)), do: :number)
  end

  # Of a union and a parse.
  def number(n), do: with({v, ""} <- Integer.parse(text(n)), do: v)
  def value(n), do: with({:ok, v} <- mix(n), do: v)
  def said(n), do: with(s when is_binary(s) <- mix(n), do: {:text, s})

  # Clauses whose values are of several types: each gives back its own.
  def inner(n), do: with({:ok, m} <- Map.fetch(%{1 => %{a: 1}, 2 => %{b: 2}}, n), {:ok, v} <- Map.fetch(m, :a), do: v)
  def texts(n), do: with({:ok, m} <- Map.fetch(%{1 => %{a: "x"}, 2 => %{a: "y"}}, n), {:ok, v} when v != "x" <- Map.fetch(m, :a), do: v)
  def both(n), do: with({:ok, a} <- Map.fetch(%{1 => "x", 2 => "y"}, n), {:ok, b} when b > 3 <- Map.fetch(%{"x" => 1, "y" => 4}, a), do: {:ok, b})

  # A fetch's else arms read the fetch, and a nil is not its :error.
  def elses(n) do
    IO.puts(with {:ok, 1} <- Map.fetch(%{1 => 1, 2 => 4}, n) do "x" else x -> inspect(x) end)
    IO.inspect(with {:ok, 1} <- Map.fetch(%{1 => 1, 2 => 4}, n) do 9 else {:ok, x} -> x; :error -> 0 end)
    IO.puts(with {:ok, _} <- res(n), [] <- Enum.take([1], n - 1) do "none" else {:error, e} -> e; [_] -> "one" end)
    IO.inspect([
      with {:ok, a} <- res(n), {:ok, b} <- Map.fetch(%{1 => 7}, a) do
        b
      else
        _ -> 0
      end
    ])
  end

  def main() do
    fetches()
    for n <- [1, 2], do: places(n)

    for n <- [1, 2, 3] do
      IO.puts("-- #{n}")
      IO.inspect(over(n))
      IO.inspect(five(n))
      IO.inspect(missing(n))
      IO.inspect(next(n))
      IO.inspect(listed(n))
      IO.inspect(nothing(n))
      IO.inspect(held(n))
      IO.inspect(struct_day(n))
      IO.inspect(field(n))
      IO.inspect(one(n))
      IO.inspect(first(n))
      IO.inspect(pair(n))
      IO.inspect(head(n))
      IO.inspect(tagged(n))
      IO.inspect(again(n))
      IO.inspect(number(n))
      IO.inspect(value(n))
      IO.inspect(said(n))
      IO.inspect(inner(n))
      IO.inspect(texts(n))
      IO.inspect(both(n))
      maybe(n)
      elses(n)
    end
  end
end

WithLeftOver.main()
