defmodule TwoTypesEqual do
  # == and != of two values the calls give one type here and two types
  # there: Elixir's answer for each call, numbers by their value, also in
  # lists and tuples, and false for values of two kinds.
  def has?(_, []), do: false
  def has?(x, [h | t]), do: x == h or has?(x, t)

  def differ?(a, b), do: a != b

  def first?(x, [h | _]), do: x == h
  def first?(_, []), do: false

  def count(_, []), do: 0
  def count(x, [h | t]), do: (if x == h, do: 1, else: 0) + count(x, t)

  def where(x, list), do: Enum.find_index(list, fn h -> h == x end)

  def any_has?(x, lists), do: Enum.any?(lists, fn l -> has?(x, l) end)
  def both?(x, y, list), do: has?(x, list) and has?(y, list)
  def pair_in?(x, y, list), do: has?({x, y}, list)
  def add_new(x, list), do: if(has?(x, list), do: list, else: [x | list])
  def dedup([]), do: []
  def dedup([h | t]), do: add_new(h, dedup(t))

  def main do
    IO.inspect(has?(4, [1, 3]))
    IO.inspect(has?(3, [1, 3]))
    IO.inspect(has?(4, ["fig"]))
    IO.inspect(has?("fig", ["kiwi", "fig"]))
    IO.inspect(has?(1, [2.0, 1.0]))
    IO.inspect(has?(1.5, [1, 2]))
    IO.inspect(has?(:fig, ["fig"]))
    IO.inspect(has?(true, [:true]))
    IO.inspect(has?({1, "a"}, [{1.0, "a"}]))
    IO.inspect(has?([1, 2], [[1.0, 2.0], [3.0]]))
    IO.inspect(has?("", []))
    IO.inspect(differ?(1, 2))
    IO.inspect(differ?(1, "a"))
    IO.inspect(differ?(2, 2.0))
    IO.inspect(differ?("a", "a"))
    IO.inspect(differ?(:a, "a"))
    IO.inspect(first?(1, ["one"]))
    IO.inspect(first?("one", ["one"]))
    IO.inspect(first?(9007199254740993, [9007199254740992.0]))
    IO.inspect(first?(0, [-0.0]))
    IO.inspect(count(1, [1, 1.0, 2]))
    IO.inspect(count("a", [:a, "a"]))
    IO.inspect(count(2.0, [2, 2, 3]))
    IO.inspect(where("c", ["a", "c"]))
    IO.inspect(where(3, ["a", "c"]))
    IO.inspect(where(2.0, [1, 2]))
    IO.inspect(has?(nil, [nil, 2]))
    IO.inspect(has?(3, [nil, 2]))
    IO.inspect(any_has?(4, [[1, 3], [4]]))
    IO.inspect(any_has?(4, [["fig"], ["kiwi"]]))
    IO.inspect(any_has?(2, [[1.0], [2.0]]))
    IO.inspect(both?(1, "a", [1.0, 2.0]))
    IO.inspect(both?(:a, :b, [:b, :a]))
    IO.inspect(pair_in?(1, "a", [{1.0, "a"}]))
    IO.inspect(pair_in?("a", 1, [{1.0, "a"}]))
    IO.inspect(has?([1, "a"], [[2, "b"], [1.0, "a"]]))
    IO.inspect(has?([:a, 2], [[2.0, :a], [:a, 2.0]]))
    IO.inspect(dedup([3, 9, 3, 1, 9]))
    IO.inspect(dedup(["a", "b", "a"]))
  end
end

TwoTypesEqual.main()
