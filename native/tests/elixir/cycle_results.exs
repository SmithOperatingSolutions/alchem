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
  end
end

CycleResults.main()
