defmodule OrderedParameters do
  # A parameter no clause types, given integers by one call and strings,
  # tuples or lists by another, whose values the body orders: <, <=, > and
  # >=, in a guard too, max and min, and Enum's sort, max, min and min_max.
  # The order is made for the type each call gives, as Elixir's is.
  def big(a, b), do: max(a, b)
  def small(a, b), do: min(a, b)
  def top(a, b, c), do: larger(larger(a, b), c)
  def before?(a, b), do: a < b
  def after?(a, b), do: a > b
  def at_most?(a, b), do: a <= b
  def at_least?(a, b), do: a >= b
  def larger(a, b) do
    if a > b, do: a, else: b
  end
  def clamp(x, lo, _hi) when x < lo, do: lo
  def clamp(x, _lo, hi) when x > hi, do: hi
  def clamp(x, _lo, _hi), do: x
  def between?(x, lo, hi), do: lo <= x and x <= hi
  def in_order(a, b) do
    if a <= b, do: {a, b}, else: {b, a}
  end
  def compare(a, b) do
    cond do
      a < b -> :lt
      a > b -> :gt
      true -> :eq
    end
  end
  def most(list), do: Enum.max(list)
  def least(list), do: Enum.min(list)
  def sorted(list), do: Enum.sort(list)
  def down(list), do: Enum.sort(list, :desc)
  def ends(list), do: Enum.min_max(list)
  def sorted?([]), do: true
  def sorted?([_]), do: true
  def sorted?([a, b | t]), do: a <= b and sorted?([b | t])
  def top2(list), do: list |> Enum.sort(:desc) |> Enum.take(2)

  def main() do
    IO.inspect(big(3, 7))
    IO.inspect(big("pear", "apple"))
    IO.inspect(big({1, "b"}, {1, "a"}))
    IO.inspect(big([1, 2], [1, 2, 0]))
    IO.inspect(big(true, false))
    IO.inspect(big(:pear, :apple))
    IO.inspect(small(1.5, 0.5))
    IO.inspect(small("pear", "apple"))
    IO.inspect(top(3, 9, 7))
    IO.inspect(top("b", "c", "a"))
    IO.inspect({before?(1, 2), before?("b", "a"), after?(1, 2), after?("b", "a")})
    IO.inspect({at_most?(2, 2), at_most?("b", "a"), at_least?(1, 2), at_least?("a", "a")})
    IO.inspect(larger(4, 2))
    IO.inspect(larger("x", "y"))
    IO.inspect(clamp(15, 0, 10))
    IO.inspect(clamp(-3, 0, 10))
    IO.inspect(clamp("m", "a", "f"))
    IO.inspect({between?(5, 1, 9), between?("z", "a", "f")})
    IO.inspect({compare(1, 2), compare("b", "a"), compare({1, 2}, {1, 2})})
    IO.inspect(most([3, 9, 4]))
    IO.inspect(most(["kiwi", "fig", "plum"]))
    IO.inspect(least([3, 9, 4]))
    IO.inspect(least(["kiwi", "fig", "plum"]))
    IO.inspect(sorted([3, 9, 4]))
    IO.inspect(sorted(["kiwi", "fig", "plum"]))
    IO.inspect(down([3, 9, 4]))
    IO.inspect(down(["b", "c", "a"]))
    IO.inspect(ends([3, 9, 4]))
    IO.inspect(ends(["kiwi", "fig", "plum"]))
    IO.inspect({sorted?([1, 2, 2]), sorted?(["b", "a"])})
    IO.inspect(top2([3, 9, 4, 1]))
    IO.inspect(top2(["kiwi", "fig", "plum"]))
    IO.inspect(in_order(7, 3))
    IO.inspect(in_order("b", "a"))
  end
end

OrderedParameters.main()
