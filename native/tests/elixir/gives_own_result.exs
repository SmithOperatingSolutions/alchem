defmodule GivesOwnResult do
  # A function without types that gives [] on one way out and, on another,
  # its own call on to another function without types: of what that one
  # makes of an empty list, with one type and with several.
  def push(x, list), do: [x | list]
  def copy([]), do: []
  def copy([h | t]), do: push(h, copy(t))

  def insert(x, []), do: [x]
  def insert(x, [h | t]) when x <= h, do: [x, h | t]
  def insert(x, [h | t]), do: [h | insert(x, t)]
  def isort([]), do: []
  def isort([h | t]), do: insert(h, isort(t))

  def append([], x), do: [x]
  def append([h | t], x), do: [h | append(t, x)]
  def rev([]), do: []
  def rev([h | t]), do: append(rev(t), h)

  def main do
    IO.inspect(copy([3, 9, 4, 1]))
    IO.inspect(copy(["a", "b"]))
    IO.inspect(copy([]))
    IO.inspect(isort([3, 9, 4, 1]))
    IO.inspect(isort(["kiwi", "fig", "plum"]))
    IO.inspect(isort([2.5, 1.5]))
    IO.inspect(isort([{2, "b"}, {1, "z"}, {2, "a"}]))
    IO.inspect(rev([1, 2, 3]))
    IO.inspect(rev([:a, :b]))
    IO.inspect(isort(rev(copy([2, 3, 1]))))
    IO.inspect(Enum.map([[2, 1], [9, 4, 6]], fn l -> isort(l) end))
  end
end

GivesOwnResult.main()
