defmodule Shape do
  def area({:circle, r}), do: 3.14159 * r * r
  def area({:rect, w, h}), do: w * h
  def area({:square, s}), do: area({:rect, s, s})
end

defmodule Sweep11Shapes do
  def main do
    shapes = [{:circle, 1.0}, {:rect, 2, 3}, {:square, 4}]
    Enum.each(shapes, fn s -> IO.puts("#{elem(s, 0)}: #{Shape.area(s)}") end)
    IO.inspect(shapes |> Enum.map(&Shape.area/1) |> Enum.max())
  end
end

Sweep11Shapes.main()
