defmodule Tree do
  def insert(nil, v), do: %{v: v, l: nil, r: nil}
  def insert(%{v: x} = n, v) when v < x, do: %{n | l: insert(n.l, v)}
  def insert(n, v), do: %{n | r: insert(n.r, v)}
  def to_list(nil), do: []
  def to_list(n), do: to_list(n.l) ++ [n.v] ++ to_list(n.r)
  def size(nil), do: 0
  def size(n), do: 1 + size(n.l) + size(n.r)
end
defmodule TreeMaps do
  def main do
    t = Enum.reduce([5, 2, 8, 1, 9], nil, &Tree.insert(&2, &1))
    IO.inspect(Tree.to_list(t))
    IO.inspect(Tree.size(t))
    IO.inspect(t.v)
    IO.inspect(t.l.v)
    u = Tree.insert(Tree.insert(nil, 3), 4)
    IO.inspect(u.r.v)
    IO.inspect(Tree.to_list(Enum.reduce([7, 6], nil, fn v, acc -> Tree.insert(acc, v) end)))
    m = %{v: 1, l: nil}
    m = %{m | l: %{v: 2, l: nil}}
    IO.inspect(m.l.v)
  end
end

TreeMaps.main()
