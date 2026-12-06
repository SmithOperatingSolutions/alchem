defmodule Tree2 do
  def build(list), do: Enum.reduce(list, :leaf, &insert(&2, &1))
  def insert(:leaf, v), do: {:node, :leaf, v, :leaf}
  def insert({:node, l, x, r}, v) when v < x, do: {:node, insert(l, v), x, r}
  def insert({:node, l, x, r}, v), do: {:node, l, x, insert(r, v)}
  def walk(:leaf), do: []
  def walk({:node, l, x, r}), do: walk(l) ++ [x] ++ walk(r)
  def depth(:leaf), do: 0
  def depth({:node, l, _, r}), do: 1 + max(depth(l), depth(r))
end

defmodule SweepLeafTree do
  def main do
    t = Tree2.build([5, 2, 8, 1, 9, 3])
    IO.inspect(Tree2.walk(t))
    IO.inspect(Tree2.depth(t))
  end
end

SweepLeafTree.main()
