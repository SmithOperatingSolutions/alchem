defmodule Graph do
  def bfs(graph, start) do
    bfs(graph, [start], MapSet.new([start]), [])
  end
  defp bfs(_graph, [], _seen, order), do: Enum.reverse(order)
  defp bfs(graph, [n | rest], seen, order) do
    next = Map.get(graph, n, []) |> Enum.reject(&MapSet.member?(seen, &1))
    bfs(graph, rest ++ next, Enum.reduce(next, seen, &MapSet.put(&2, &1)), [n | order])
  end
end

defmodule Sweep13Graph do
  def main do
    g = %{1 => [2, 3], 2 => [4], 3 => [4], 4 => []}
    IO.inspect(Graph.bfs(g, 1))
  end
end

Sweep13Graph.main()
