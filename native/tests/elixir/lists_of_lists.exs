defmodule ListsOfLists do
  # A parameter without a type given lists of lists, of integers here and
  # of strings there: a list of lists of any type, so that each inner list
  # is still a list.
  def in_any?(x, lists), do: Enum.any?(lists, fn l -> x in l end)
  def firsts(lists), do: Enum.map(lists, fn l -> hd(l) end)
  def sizes(lists), do: Enum.map(lists, fn l -> length(l) end)
  def onto_each(x, lists), do: Enum.map(lists, fn l -> [x | l] end)
  def count(x, lists), do: Enum.count(lists, fn l -> Enum.member?(l, x) end)
  def sorted(lists), do: Enum.map(lists, fn l -> Enum.sort(l) end)
  def row?(x, [h | t]), do: x in h or row?(x, t)
  def row?(_x, []), do: false
  def flat([]), do: []
  def flat([h | t]), do: h ++ flat(t)
  def deep(lists), do: Enum.map(lists, fn l -> Enum.map(l, fn m -> length(m) end) end)

  def main do
    IO.inspect(in_any?(4, [[1, 3], [4]]))
    IO.inspect(in_any?("kiwi", [["fig"], ["plum"]]))
    IO.inspect(firsts([[1, 3], [4]]))
    IO.inspect(firsts([["fig"], ["plum"]]))
    IO.inspect(sizes([[1, 3], [4]]))
    IO.inspect(sizes([[:a], [], [:b, :c]]))
    IO.inspect(onto_each(4, [[1, 3], [4]]))
    IO.inspect(onto_each("kiwi", [["fig"], []]))
    IO.inspect(count(4, [[1, 4], [4]]))
    IO.inspect(count("kiwi", [["fig"], ["plum"]]))
    IO.inspect(sorted([[2, 1], [9, 4, 6]]))
    IO.inspect(sorted([["b", "a"]]))
    IO.inspect(row?(4, [[1, 3], [4]]))
    IO.inspect(row?("b", [["a"], ["c"]]))
    IO.inspect(flat([[1, 3], [4]]))
    IO.inspect(flat([["fig"], ["plum", "kiwi"]]))
    IO.inspect(deep([[[1], [2, 3]]]))
    IO.inspect(deep([[["a", "b"]], [[]]]))
  end
end

ListsOfLists.main()
