defmodule Sets do
  def common(a, b), do: MapSet.intersection(MapSet.new(a), MapSet.new(b)) |> MapSet.to_list() |> Enum.sort()
  def only_first(a, b), do: MapSet.difference(MapSet.new(a), MapSet.new(b)) |> Enum.sort()
  def unique_count(lists), do: lists |> Enum.concat() |> MapSet.new() |> MapSet.size()
end

defmodule SweepSets do
  def main do
    IO.inspect(Sets.common([1, 2, 3], [2, 3, 4]))
    IO.inspect(Sets.only_first([1, 2, 3], [2]))
    IO.inspect(Sets.unique_count([[1, 2], [2, 3], [3, 4]]))
    IO.inspect(MapSet.member?(MapSet.new(["a"]), "a"))
  end
end

SweepSets.main()
