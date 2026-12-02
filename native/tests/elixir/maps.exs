defmodule Maps do
  def describe(m) do
    case m do
      %{x: 0, y: 0} -> "origin"
      %{x: x, y: 0} -> "on the x axis at #{x}"
      %{x: _, y: y} -> "at height #{y}"
      _ -> "elsewhere"
    end
  end

  def main do
    point = %{x: 1, y: 2}
    IO.inspect(point)
    IO.inspect({point.x, point.y})
    moved = %{point | x: 10}
    IO.inspect(moved)
    IO.inspect(%{moved | x: moved.x + 1, y: 5})
    IO.inspect(%{point | :y => 7})
    IO.puts(describe(%{x: 0, y: 0}))
    IO.puts(describe(%{x: 3, y: 0}))
    IO.puts(describe(%{point | y: 9}))
    nested = %{inner: %{depth: 1}}
    IO.inspect(nested.inner.depth)
    IO.inspect(%{nested | inner: %{depth: 2}})
    words = %{"one" => 1}
    IO.inspect(%{words | "one" => 11})
  end
end

Maps.main()
