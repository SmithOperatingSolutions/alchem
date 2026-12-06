defmodule Shapes3 do
  defstruct [:kind, :size]
  def area(%Shapes3{kind: :square, size: s}), do: s * s
  def area(%Shapes3{kind: :circle, size: r}), do: Float.round(3.14159 * r * r, 2)
end
defmodule Sweep13Shapes do
  def main do
    shapes = [%Shapes3{kind: :square, size: 3}, %Shapes3{kind: :circle, size: 2}]
    Enum.each(shapes, fn s -> IO.puts("#{s.kind}: #{Shapes3.area(s)}") end)
  end
end

Sweep13Shapes.main()
