defmodule ReferencedUntyped do
  # &f/2 and &f/1 of a function without types, given where the values are
  # of several types: the function is of any type, as its call would make
  # it, and an empty list a reduce starts from is of what it makes of one.
  def insert(x, []), do: [x]
  def insert(x, [h | t]) when x <= h, do: [x, h | t]
  def insert(x, [h | t]), do: [h | insert(x, t)]
  def isort(list), do: Enum.reduce(list, [], &insert/2)

  def push(x, list), do: [x | list]
  def back(list), do: Enum.reduce(list, [], &push/2)
  def back2(list), do: Enum.reduce(list, [], &push(&1, &2))

  def twice(x), do: {x, x}
  def pairs(list), do: Enum.map(list, &twice/1)

  def add(x, n), do: n + String.length(inspect(x))
  def size(list), do: Enum.reduce(list, 0, &add/2)

  def same?(x), do: x == x
  def kept(list), do: Enum.filter(list, &same?/1)

  def wrap(x), do: [x]
  def wrapped(list), do: Enum.flat_map(list, &wrap/1)

  def label(x), do: "<#{inspect(x)}>"
  def labels(list), do: Enum.map(list, &label/1)

  def main do
    IO.inspect(isort([3, 9, 4, 1]))
    IO.inspect(isort(["kiwi", "fig", "plum"]))
    IO.inspect(isort([2.5, 0.5]))
    IO.inspect(back([1, 2, 3]))
    IO.inspect(back(["a", "b"]))
    IO.inspect(back2([1, 2, 3]))
    IO.inspect(back2([:x, :y]))
    IO.inspect(pairs([3, 9]))
    IO.inspect(pairs(["kiwi"]))
    IO.inspect(twice(:alone))
    IO.inspect(size([3, 9, 4, 1]))
    IO.inspect(size(["kiwi", "fig"]))
    IO.inspect(kept([1, 2]))
    IO.inspect(kept(["a"]))
    IO.inspect(wrapped([1, 2]))
    IO.inspect(wrapped(["a"]))
    IO.inspect(labels([1, 2]))
    IO.inspect(labels(["a", "b"]))
  end
end

ReferencedUntyped.main()
