defmodule EmptyAccumulator do
  # The empty list a reduce starts from, which its function gives to a
  # function without types: of what that one makes of it.
  def push(x, list), do: [x | list]
  def onto(list, x), do: list ++ [x]
  def insert(x, []), do: [x]
  def insert(x, [h | t]) when x <= h, do: [x, h | t]
  def insert(x, [h | t]), do: [h | insert(x, t)]
  def has?(_x, []), do: false
  def has?(x, [h | t]), do: x == h or has?(x, t)
  def add(x, []), do: [x]
  def add(x, [h | t]), do: [h | add(x, t)]

  def backwards(list), do: Enum.reduce(list, [], fn x, acc -> push(x, acc) end)
  def copy(list), do: Enum.reduce(list, [], fn x, acc -> onto(acc, x) end)
  def isort(list), do: Enum.reduce(list, [], fn x, acc -> insert(x, acc) end)
  def uniq(list), do: Enum.reduce(list, [], fn x, acc -> if has?(x, acc), do: acc, else: add(x, acc) end)
  def lengths(words), do: Enum.reduce(words, [], fn w, acc -> insert(String.length(w), acc) end)
  def pairs(list), do: Enum.reduce(list, [], fn x, acc -> insert({x, x}, acc) end)
  def left(list), do: List.foldl(list, [], fn x, acc -> insert(x, acc) end)
  def right(list), do: List.foldr(list, [], fn x, acc -> push(x, acc) end)
  def descending(list), do: list |> Enum.reduce([], fn x, acc -> insert(x, acc) end) |> Enum.reverse()

  def main do
    IO.inspect(backwards([3, 9, 4, 1]))
    IO.inspect(backwards(["kiwi", "fig"]))
    IO.inspect(backwards([]))
    IO.inspect(copy([1.5, 2.5]))
    IO.inspect(copy([:a, :b]))
    IO.inspect(isort([3, 9, 4, 1]))
    IO.inspect(isort(["kiwi", "fig", "plum"]))
    IO.inspect(isort([2.5, 1.5]))
    IO.inspect(isort([{2, "b"}, {1, "z"}, {2, "a"}]))
    IO.inspect(uniq([3, 9, 3, 1, 9]))
    IO.inspect(uniq(["a", "b", "a"]))
    IO.inspect(lengths(["kiwi", "fig", "plum"]))
    IO.inspect(pairs([2, 1]))
    IO.inspect(pairs(["b", "a"]))
    IO.inspect(left([3, 9, 4, 1]))
    IO.inspect(left(["kiwi", "fig"]))
    IO.inspect(right([3, 9, 4, 1]))
    IO.inspect(right([true, false]))
    IO.inspect(descending([3, 9, 4, 1]))
    IO.inspect(descending(["kiwi", "fig", "plum"]))
  end
end

EmptyAccumulator.main()
