defmodule Point do
  defstruct x: 1, y: 2
end

defmodule Line do
  defstruct a: nil, b: nil
end

defmodule StructMaps do
  def make(), do: %Point{x: 7, y: 8}

  def main do
    p = %Point{x: 3, y: 4}
    l = %Line{a: %Point{x: 1, y: 2}, b: %Point{x: 5, y: 6}}
    IO.inspect(Map.get(p, :x))
    IO.inspect(Map.get(p, :y, 0))
    IO.inspect(Map.get(p, :z))
    IO.inspect(Map.get(make(), :x))
    IO.inspect(Map.get(l.b, :x))
    IO.inspect(Map.fetch(p, :y))
    IO.inspect(Map.fetch(p, :z))
    IO.inspect(Map.fetch!(p, :x))
    IO.inspect(Map.fetch!(l.a, :y))
    IO.inspect(Map.has_key?(p, :x))
    IO.inspect(Map.has_key?(p, :z))
    IO.inspect(Map.has_key?(p, :__struct__))
    IO.inspect(Map.keys(p))
    IO.inspect(p.__struct__)
    IO.inspect(Map.get(p, :__struct__))
    IO.inspect(p.__struct__ == Point)

    try do
      raise ArgumentError, "bad"
    rescue
      e in ArgumentError -> IO.inspect(e.__struct__)
    end

    case Map.fetch(p, :x) do
      {:ok, v} -> IO.inspect(v + 1)
      :error -> IO.puts("none")
    end
  end
end

StructMaps.main()
