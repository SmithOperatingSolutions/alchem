defmodule Shape do
  def area({:circle, r}), do: 3.14159 * r * r
  def area({:rect, w, h}), do: w * h
  def name({:circle, _}), do: "circle"
  def name({:rect, _, _}), do: "rect"
end

defmodule NumberShapes do
  def main do
    s = {:circle, 1.0}
    IO.puts(Shape.name(s))
    r = {:rect, 2, 3}
    IO.puts(Shape.name(r))
    shapes = [{:circle, 1.0}, {:rect, 2, 3}]
    IO.inspect(Enum.map(shapes, fn s -> Shape.area(s) * 2 end))
    IO.inspect(Enum.sum(Enum.map(shapes, &Shape.area/1)))
    IO.inspect(Shape.area(r) + 1)
    IO.inspect(Shape.area(r) > 5)
    IO.inspect(Shape.area(r) / 4)
    IO.inspect(Shape.area(r) == 6)
    IO.inspect(Shape.area(s) - 1)
    Enum.each(shapes, fn s -> IO.puts("area #{Shape.area(s)}") end)
  end
end

NumberShapes.main()
