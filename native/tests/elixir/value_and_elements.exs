defmodule ValueAndElements do
  # A value and a list, neither typed, given integers by one call and
  # strings or tuples by another: the value is of the type of the list's
  # elements, so the two are compared and put together. A call that gives
  # a value of one type and a list of another (pair) keeps them apart.
  def has?(_x, []), do: false
  def has?(x, [h | t]), do: x == h or has?(x, t)
  def count(list, x), do: length(Enum.filter(list, fn y -> y == x end))
  def without(list, x), do: Enum.reject(list, fn y -> y == x end)
  def above(list, x), do: Enum.filter(list, fn y -> y > x end)
  def between(list, lo, hi), do: Enum.filter(list, fn y -> lo <= y and y <= hi end)
  def swap(list, from, to), do: Enum.map(list, fn y -> if y == from, do: to, else: y end)
  def push(list, x), do: [x | list]
  def append(list, x), do: list ++ [x]
  def index(list, x), do: Enum.find_index(list, fn y -> y == x end)
  def member?(list, x), do: x in list
  def pair(x, list), do: {x, length(list)}

  def main do
    IO.inspect(has?(4, [1, 3, 9]))
    IO.inspect(has?(9, [1, 3, 9]))
    IO.inspect(has?("kiwi", ["fig", "kiwi"]))
    IO.inspect(has?({1, "a"}, [{1, "b"}, {1, "a"}]))
    IO.inspect(count([3, 9, 3, 1], 3))
    IO.inspect(count(["fig", "kiwi"], "plum"))
    IO.inspect(without([3, 9, 3, 1], 3))
    IO.inspect(without(["fig", "kiwi"], "fig"))
    IO.inspect(above([3, 9, 4, 1], 3))
    IO.inspect(above(["kiwi", "fig", "plum"], "kiwi"))
    IO.inspect(between([1, 5, 9, 3], 2, 6))
    IO.inspect(between(["a", "m", "z"], "b", "n"))
    IO.inspect(swap([1, 2, 1], 1, 7))
    IO.inspect(swap(["a", "b"], "b", "c"))
    IO.inspect(push([1, 2], 0))
    IO.inspect(push(["b"], "a"))
    IO.inspect(append([1, 2], 3))
    IO.inspect(append(["a"], "b"))
    IO.inspect(index([3, 9, 4], 4))
    IO.inspect(index(["fig", "kiwi"], "plum"))
    IO.inspect(member?([3, 9, 4], 9))
    IO.inspect(member?(["fig"], "kiwi"))
    IO.inspect(member?([:a, :b], :b))
    IO.inspect(pair(1, [1, 2]))
    IO.inspect(pair("a", ["b"]))
    IO.inspect(pair(1, ["a", "b", "c"]))
    IO.inspect(pair("z", [1]))
  end
end

ValueAndElements.main()
