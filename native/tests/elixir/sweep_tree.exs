defmodule Tree do
  defstruct value: nil, left: nil, right: nil

  def insert(nil, v), do: %Tree{value: v}
  def insert(%Tree{value: x} = t, v) when v < x, do: %Tree{t | left: insert(t.left, v)}
  def insert(%Tree{} = t, v), do: %Tree{t | right: insert(t.right, v)}

  def to_list(nil), do: []
  def to_list(%Tree{value: v, left: l, right: r}), do: to_list(l) ++ [v] ++ to_list(r)

  def size(nil), do: 0
  def size(%Tree{left: l, right: r}), do: 1 + size(l) + size(r)
end

defmodule Point do
  defstruct x: 0, label: nil

  def near(%Point{x: x} = p, limit) when x < limit and x > 0, do: {:near, p.x}
  def near(%Point{} = p, _limit), do: {:far, p.x}
end

defmodule SweepTree do
  def main do
    tree = Enum.reduce([5, 3, 8, 1, 4], nil, fn v, t -> Tree.insert(t, v) end)
    IO.inspect(Tree.to_list(tree))
    IO.inspect(Tree.size(tree))
    IO.inspect(Tree.size(nil))
    small = Tree.insert(Tree.insert(nil, 2), 1)
    IO.inspect(small)
    IO.inspect(small.left)
    IO.inspect(small.right)
    IO.inspect(small.left.value)
    IO.inspect(Point.near(%Point{x: 3}, 5))
    IO.inspect(Point.near(%Point{x: 9, label: "far"}, 5))
    IO.inspect(%Point{x: 1})
  end
end

SweepTree.main()
