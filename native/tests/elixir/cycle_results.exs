defmodule CycleResults do
  @moduledoc "Functions that end in calls of each other, or of another, give one type, whatever each of them ends in."

  # Tuples of a tag, of one shape and of several.
  def a(n, acc) when n > 0, do: b(n - 1, acc)
  def a(0, acc), do: {:a, acc}

  def b(n, acc) when n > 0, do: a(n - 1, acc)
  def b(0, acc), do: {:b, acc}

  def one(n, acc) when n > 0, do: two(n - 1, acc + 1)
  def one(_, acc), do: {:end, acc}

  def two(n, acc) when n > 0, do: three(n - 1, acc + 1)
  def two(_, acc), do: {:do, acc, "two"}

  def three(n, acc) when n > 0, do: one(n - 1, acc + 1)
  def three(_, _), do: nil

  # {:ok, value} in one, {:error, reason} of an atom and of a text in others.
  def open(n) when n > 9, do: {:ok, n}
  def open(n), do: shut(n + 4)

  def shut(3), do: {:error, :three}
  def shut(n) when n < 0, do: {:error, "below #{n}"}
  def shut(n), do: open(n + 1)

  # A value or nil, an empty list, an integer beside a float.
  def find(0), do: nil
  def find(n) when n > 6, do: [n]
  def find(n), do: miss(n * 2)

  def miss(4), do: []
  def miss(n), do: find(n - 2)

  def half(n) when n > 8, do: n / 2
  def half(n), do: whole(n + 1)

  def whole(5), do: 5
  def whole(n), do: half(n + 1)

  # No cycle: what another gives, with a way out more, and through a name.
  def ask(n) when n > 2, do: a(n, n)
  def ask(0), do: :none
  def ask(n), do: {:few, n, size(n)}

  def told(n) do
    r = ask(n)
    if n == 9, do: {:nine, n}, else: r
  end

  def checked(n) when n > 1, do: open(n)
  def checked(_), do: {:error, "small"}

  # What a function not read yet gives is not taken for this one's.
  def size(n), do: if(n > 1, do: n)

  # One tag, with values of several types.
  def same(n) when n > 5, do: {:v, n}
  def same(n) when n < 0, do: {:v, nil}
  def same(n), do: same(n + 3)

  # nil in one clause and a value in another, before it or after it, in a
  # tuple, a list and a map, alone and through a cycle.
  def pair(n, _) when n > 5, do: {n, nil}
  def pair(n, k), do: {n, k}

  def last(n, k) when n < 2, do: [k]
  def last(n, k) when n > 5, do: keyed(n - 5, k)
  def last(_, _), do: [nil]

  def keyed(n, k) when n > 3, do: last(n - 3, k)
  def keyed(n, k), do: [k, "#{n}"]

  def record(n, k) when n < 2, do: %{k: k, n: n}
  def record(n, _), do: %{k: nil, n: n}

  # A part of several plain types, and a clause that only fails.
  def token([?t | r]), do: {true, r}
  def token([c | r]) when c in ?0..?9, do: {c - ?0, r}
  def token([?- | r]), do: {:minus, r}
  def token(_), do: raise(ArgumentError, "no token")

  def tokens([], acc), do: Enum.reverse(acc)

  def tokens(l, acc) do
    {v, rest} = token(l)
    tokens(rest, [v | acc])
  end

  def down(0), do: raise("none left")
  def down(1), do: {:left, 1}
  def down(n), do: skip(n - 1)
  def skip(n) when n > 8, do: refused(n)
  def skip(n), do: down(n - 1)
  def refused(n), do: raise(ArgumentError, "#{n} is too many")

  def tried(n) do
    try do
      IO.inspect(down(n))
      :ok
    rescue
      e ->
        IO.puts(Exception.message(e))
        :failed
    end
  end

  def value(n) do
    case told(n) do
      {:a, v} -> v
      {:b, v} -> v * 10
      {:few, v, nil} -> -v
      {:few, _, s} -> s
      other -> other == :none
    end
  end

  def main do
    IO.inspect({a(4, 1), a(3, 1), b(4, 2)})
    IO.inspect(Enum.map(0..4, fn n -> one(n, 0) end))
    IO.inspect(Enum.map([0, 3, -1, -9, 12], fn n -> {open(n), shut(n)} end))
    IO.inspect({find(0), find(8), Enum.map([2, 3, 5], fn n -> {find(n), miss(n)} end)})
    IO.inspect(Enum.map([1, 3, 4, 7], fn n -> half(n) end))
    IO.inspect(Enum.map([0, 1, 2, 3, 4, 9], fn n -> told(n) end))
    IO.inspect(Enum.map([1, 5], fn n -> checked(n) end))
    IO.inspect(Enum.map([-1, 1, 6], fn n -> same(n) end))
    IO.inspect({value(2), value(1), value(3)})
    IO.inspect({pair(9, 7), pair(1, 7), last(1, "a"), last(9, "b"), last(6, "c"), last(3, "d")})
    IO.inspect({record(1, 7), record(2, 7)})
    IO.inspect(tokens(~c"4-t", []))
    IO.inspect(Enum.map([1, 3, 4, 20], fn n -> tried(n) end))
  end
end

CycleResults.main()
