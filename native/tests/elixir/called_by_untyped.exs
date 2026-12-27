defmodule CalledByUntyped do
  # A function without types that only another function without types
  # calls, with the values that one is given: where the calls give the
  # outer one integers here and strings or tuples there, the inner one is
  # of any type too.
  def first(a, _b), do: a
  def top(a, b, c), do: first(first(a, b), c)
  def pair(x, list), do: {x, length(list)}
  def wrap(x, list), do: pair(x, list)
  def tag(x, list), do: {x, list}
  def both(x, list), do: tag(x, Enum.map(list, fn y -> {y, y} end))
  def onto([], acc), do: acc
  def onto([h | t], acc), do: onto(t, [h | acc])
  def rev(list), do: onto(list, [])
  def same(a, b), do: a == b
  def twin?(a, b), do: same(a, b)
  def larger(a, b), do: max(a, b)
  def largest(a, b, c), do: larger(larger(a, b), c)
  def third(x), do: {x}
  def second(x), do: third(x)
  def outer(x), do: second(x)
  def each(list), do: Enum.map(list, fn x -> second(x) end)

  def main do
    IO.inspect(top(3, 9, 7))
    IO.inspect(top(:a, :b, :c))
    IO.inspect(top("b", "c", "a"))
    IO.inspect(wrap(1, [1]))
    IO.inspect(wrap("a", ["b"]))
    IO.inspect(wrap("a", [1, 2]))
    IO.inspect(both(1, [2]))
    IO.inspect(both("a", ["b"]))
    IO.inspect(rev([1, 2, 3]))
    IO.inspect(rev(["a", "b"]))
    IO.inspect(rev([{1, "a"}, {2, "b"}]))
    IO.inspect(twin?(1, 1))
    IO.inspect(twin?("a", "b"))
    IO.inspect(twin?({1, 2}, {1, 2}))
    IO.inspect(largest(3, 9, 7))
    IO.inspect(largest("b", "c", "a"))
    IO.inspect(largest({1, "b"}, {1, "a"}, {0, "z"}))
    IO.inspect(outer(1))
    IO.inspect(outer("a"))
    IO.inspect(outer([1]))
    IO.inspect(each([1, 2]))
    IO.inspect(each(["a"]))
  end
end

CalledByUntyped.main()
