defmodule Shapes do
  def map_same(x, y) when is_map(x) and x == y, do: :same
  def map_same(_, _), do: :other
  def list_unlike(x, y) when is_list(x) and x != y, do: :unlike
  def list_unlike(_, _), do: :alike
  def tuple_strict(x, y) when is_tuple(x) and x === y, do: :same
  def tuple_strict(_, _), do: :other

  # The other side, which no clause tells apart, given several shapes.
  def untold(x, y) when is_map(x) and x == y, do: :same_map
  def untold(x, y) when is_list(x), do: y != x
  def untold(_, _), do: :other

  def both(x, y) when is_list(x) and is_list(y), do: x == y
  def both(x, y) when is_map(x) and is_map(y), do: x != y
  def both(x, y) when is_integer(x) and is_float(y), do: x == y
  def both(_, _), do: :neither

  def in_case(x, y) when is_map(x) or is_list(x) do
    case x do
      m when is_map(m) and m == y -> :same_map
      l when is_list(l) and l == y -> :same_list
      _ -> :other
    end
  end
  def in_case(_, _), do: :none

  def held(x, y) when is_tuple(x) or is_atom(x), do: x == y
  def held(_, _), do: false
end

defmodule ShapeEquality do
  def pick(n), do: if(n > 0, do: :ready, else: :done)

  def main do
    IO.inspect(Shapes.map_same(%{"k" => 1}, %{"k" => 1.0}))
    IO.inspect({Shapes.untold(%{"k" => 1}, %{"k" => 1.0}), Shapes.untold(%{"k" => 1}, [1]), Shapes.untold(%{a: 1, b: 2}, %{a: 1, b: 2})})
    IO.inspect({Shapes.untold([1], [1.0]), Shapes.untold([1], %{a: 1, b: 2}), Shapes.untold({1}, {1})})
    IO.inspect(Shapes.map_same(%{"k" => 1}, %{"k" => 1.5}))
    IO.inspect(Shapes.list_unlike([1, 2], [1.0, 2.0]))
    IO.inspect(Shapes.list_unlike([1, 2], [1.0, 2.5]))
    IO.inspect(Shapes.tuple_strict({1, "a"}, {1.0, "a"}))
    IO.inspect(Shapes.both([[1], [2]], [[1.0], [2.0]]))
    IO.inspect(Shapes.both(%{"k" => 1}, %{"k" => 1.0}))
    IO.inspect(Shapes.both(1, 1.0))
    IO.inspect(Shapes.both(1, 1.5))
    IO.inspect(Shapes.both([1], {1}))
    IO.inspect(Shapes.in_case(%{"k" => 1}, %{"k" => 1.0}))
    IO.inspect(Shapes.in_case(%{"k" => 1}, %{"k" => 2.0}))
    pair = {:ok, 2}
    IO.inspect({Shapes.held({:ok, 2}, pair), Shapes.held({:ok, 3}, pair), Shapes.held(:ok, pair)})

    send(self(), {:ok, 3})
    send(self(), :ready)
    send(self(), [1, 2])
    send(self(), 3)
    want = {:ok, 3}
    state = pick(1)
    receive do
      m -> IO.inspect({m == want, want == m, m != want, m === want, m == {:ok, 3}, m == state})
    end
    receive do
      m -> IO.inspect({m == state, state == m, m != state, m == :ready, m == :done, m == want})
    end
    receive do
      m -> IO.inspect({m == [1.0, 2.0], [1.0, 2.0] == m, m != [1.0, 2.0], m === [1.0, 2.0], m == want})
    end
    receive do
      m when m == 3.0 -> IO.puts("three by value")
      _ -> IO.puts("another")
    end
  end
end

ShapeEquality.main()
