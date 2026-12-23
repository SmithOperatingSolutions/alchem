# Lists, maps and sets of types of their own, an integer's and a string's,
# are equal where both are empty and never otherwise. Alchem refuses
# a == b of two such, which it cannot settle when compiling, and says to
# test that each is empty: this is what it says to write. Two that differ
# only in which of their numbers are integers and which floats are
# compared by value, and two that are never equal are false.
defmodule Main do
  def ints(n), do: Enum.filter([1, 2, 3], fn x -> x > n end)
  def texts(n), do: Enum.filter(["a", "b"], fn x -> String.length(x) > n end)
  def floats(n), do: Enum.filter([1.5, 2.0, 3.0], fn x -> x > n end)

  def lists(n) do
    a = ints(n)
    b = texts(n)
    {a == [] and b == [], a != [] or b != [], Enum.empty?(a) and Enum.empty?(b)}
  end

  def maps(n) do
    a = Map.new(ints(n), fn x -> {x, 1} end)
    b = Map.new(texts(n), fn x -> {x, 1} end)
    {a == %{} and b == %{}, map_size(a) == 0 and map_size(b) == 0}
  end

  def sets(n) do
    a = MapSet.new(ints(n))
    b = MapSet.new(texts(n))
    {MapSet.size(a) == 0 and MapSet.size(b) == 0, Enum.empty?(a) and Enum.empty?(b)}
  end

  def tuples(n) do
    {a, x} = {ints(n), 1}
    {b, y} = {texts(n), 1}
    a == [] and b == [] and x == y
  end

  def numbers(n) do
    a = ints(n)
    b = floats(n)
    {a == b, a != b, {a, 1} == {b, 1.0}, [a] == [b]}
  end

  def never(n) do
    a = ints(n)
    b = texts(n)

    {{a, 1} == {b, "one"}, {a, 1} == {b, 1, 2}, a == MapSet.new(a), a == Map.new(a, fn x -> {x, x} end),
     a == Enum.join(b), a == {a, 1}, a != length(a), ints(n) == Enum.join(texts(n)), {ints(n), 1} != {texts(n), :one}}
  end

  def main() do
    for n <- [0, 2, 9] do
      IO.inspect({n, lists(n), maps(n), sets(n), tuples(n)})
      IO.inspect({n, numbers(n)})
      IO.inspect({n, never(n)})
    end
  end
end

Main.main()
