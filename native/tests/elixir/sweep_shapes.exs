defmodule Shape do
  def area({:circle, r}), do: 3.14159 * r * r
  def area({:rect, w, h}), do: w * h
  def area({:square, s}), do: s * s
  def describe(shape) do
    case shape do
      {:circle, _} -> "round"
      {:rect, w, h} when w == h -> "square-ish"
      _ -> "angular"
    end
  end
end

defmodule SweepShapes do
  def main do
    shapes = [{:circle, 1.0}, {:rect, 2, 3}, {:square, 2}]
    Enum.each(shapes, fn s -> IO.puts("#{Shape.describe(s)}: #{Shape.area(s)}") end)
    IO.inspect(Shape.area({:circle, 2.0}))
    IO.puts(Shape.describe({:rect, 2, 2}))
    Enum.each(shapes, fn s -> IO.puts(Shape.area(s)) end)
  end
end

SweepShapes.main()
