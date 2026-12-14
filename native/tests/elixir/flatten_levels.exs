defmodule FlattenLevels do
  def nested(x), do: List.flatten(x)

  @type item :: integer | String.t()
  @spec items() :: [item]
  def items(), do: [1, "a"]

  def main() do
    IO.inspect(List.flatten([1, 2, 3]))
    IO.inspect(List.flatten([[1], [2, 3]]))
    IO.inspect(List.flatten([[[1]], [[2, 3]]]))
    IO.inspect(List.flatten([[[[5]]], [[[6, 7]], [[8]]]]))
    IO.inspect(List.flatten([[[[[-1]]]], [[[[1000, 2000]]]]]))
    x = [[[1, 2]], [[3]]]
    IO.inspect(List.flatten(x))
    IO.inspect(List.flatten([[[[5]]]]))
    IO.inspect(List.flatten([[], [1], []]))
    IO.inspect(List.flatten([[[]], [[1], []], []]))
    IO.inspect(List.flatten([[[[]]], [[[2]], []], [[]]]))
    IO.inspect(List.flatten([[[], []], [[3], [], [4]]]))
    IO.inspect(List.flatten([[1], [2]], [3, 4]))
    IO.inspect(List.flatten([[[1]], [[2]]], [3]))
    IO.inspect(List.flatten([[[[1]]], [[[2], [3]]]], [4, 5]))
    IO.inspect(List.flatten([1, 2], [3]))
    IO.inspect(List.flatten([[[], [6]]], []))
    IO.inspect(List.flatten([[], []], [-7]))
    IO.inspect(List.flatten([["a", "b"], ["c"]]))
    IO.inspect(List.flatten([[["ab"]], [["c", "d"]]]))
    IO.inspect(List.flatten([[{1, [2]}], [{3, [4, 5]}]]))
    IO.inspect(List.flatten([[[{:x, [1]}]], [[{:y, [2]}]]]))
    IO.inspect(List.flatten([[%{a: [1]}], [%{a: [2, 3]}]]))
    IO.inspect(List.flatten([[[%{"k" => [[1]]}]]]))
    IO.inspect(List.flatten([[["a"]], [["b"]]], ["c"]))
    IO.inspect([[[1]], [[2, 3]]] |> List.flatten())
    IO.inspect(Enum.map([[[[1]], [[2]]], [[[3]]]], &List.flatten/1))
    IO.inspect(Enum.map([[[1]], [[2, 3]]], fn l -> List.flatten(l) end))
    IO.inspect(Enum.sum(List.flatten([[[1, 2]], [[3]], [[4, 5, 6]]])))
    IO.inspect(length(List.flatten([[[1, 2]], [[3]]])))
    IO.inspect(List.flatten([[[1]], [[2]]]) == [1, 2])
    IO.inspect(Enum.map(List.flatten([[[1, 2]], [[3]]]), fn n -> n * 10 end))
    IO.inspect(nested([[[1]], [[2, 3]]]))
    IO.inspect(:lists.flatten([[[4]], [[5, 6]]]))
    IO.inspect(Enum.flat_map([[[1]], [[2, 3]]], fn l -> l end))
    IO.inspect(Enum.concat([[[1]], [[2, 3]]]))
    IO.inspect(List.flatten([{1, [2]}, {3, []}]))
    IO.inspect(List.flatten([~c"ab", ~c"cd"]))
    IO.inspect(List.flatten([[items()], [items(), items()]]))
    IO.inspect(List.flatten([1..3]))
    IO.inspect(List.flatten([[1..2], [3..4]]))
    IO.inspect(Enum.flat_map_reduce([[[1]], [[2]]], 0, fn l, acc -> {l, acc + 1} end))
  end
end

FlattenLevels.main()
