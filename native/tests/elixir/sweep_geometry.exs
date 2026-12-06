defmodule Geometry do
  @pi 3.14159
  def area({:circle, r}), do: @pi * r * r
  def area({:rectangle, w, h}), do: w * h
  def area({:triangle, b, h}), do: b * h / 2
  def perimeter({:circle, r}), do: 2 * @pi * r
  def perimeter({:rectangle, w, h}), do: 2 * (w + h)
  def scale({:circle, r}, k), do: {:circle, r * k}
  def scale({:rectangle, w, h}, k), do: {:rectangle, w * k, h * k}
end

defmodule SweepGeometry do
  def main do
    shapes = [{:circle, 2}, {:rectangle, 3, 4}, {:triangle, 6, 5}]
    Enum.each(shapes, fn s -> IO.puts("#{elem(s, 0)}: #{Geometry.area(s)}") end)
    IO.inspect(Geometry.perimeter({:rectangle, 3, 4}))
    IO.inspect(Geometry.scale({:circle, 2}, 3))
    IO.inspect(shapes |> Enum.map(&Geometry.area/1) |> Enum.max())
  end
end

SweepGeometry.main()
