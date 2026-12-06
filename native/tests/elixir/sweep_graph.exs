defmodule Graph do
  def new, do: %{}
  def add_edge(g, a, b) do
    g |> Map.update(a, [b], &[b | &1]) |> Map.update(b, [a], &[a | &1])
  end
  def neighbors(g, v), do: Map.get(g, v, []) |> Enum.sort()
  def bfs(g, start) do
    bfs(g, [start], MapSet.new([start]), [])
  end
  defp bfs(_g, [], _seen, order), do: Enum.reverse(order)
  defp bfs(g, [v | queue], seen, order) do
    next = neighbors(g, v) |> Enum.reject(&MapSet.member?(seen, &1))
    bfs(g, queue ++ next, Enum.reduce(next, seen, &MapSet.put(&2, &1)), [v | order])
  end
end

defmodule SweepGraph do
  def main do
    g = Graph.new() |> Graph.add_edge(:a, :b) |> Graph.add_edge(:a, :c) |> Graph.add_edge(:b, :d)
    IO.inspect(Graph.neighbors(g, :a))
    IO.inspect(Graph.bfs(g, :a))
  end
end

SweepGraph.main()
