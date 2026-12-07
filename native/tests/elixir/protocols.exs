defmodule Circle do
  defstruct [:radius]
end

defmodule Rect do
  defstruct [:width, :height]
end

defprotocol Shape do
  def area(shape)
  def describe(shape, unit)
end

defprotocol Show do
  def show(value)
end

defimpl Shape, for: Circle do
  def area(circle) do
    3.0 * circle.radius * circle.radius
  end

  def describe(circle, unit) do
    "circle of radius #{circle.radius}#{unit}"
  end
end

defimpl Shape, for: Rect do
  def area(rect) do
    rect.width * rect.height
  end

  def describe(rect, unit) do
    "#{rect.width}#{unit} by #{rect.height}#{unit}"
  end
end

defimpl Show, for: Integer do
  def show(n) do
    "int #{n}"
  end
end

defimpl Show, for: Atom do
  def show(name) do
    "atom #{name}"
  end
end

defimpl Show, for: List do
  def show(items) do
    "#{length(items)} items"
  end
end

defimpl Show, for: Rect do
  def show(rect) do
    "rect " <> Shape.describe(rect, "cm")
  end
end

defmodule Protocols do
  def main() do
    circle = %Circle{radius: 2.0}
    rect = %Rect{width: 2.0, height: 3.0}
    IO.puts("#{Shape.area(circle)} #{Shape.area(rect)}")
    IO.puts(Shape.describe(circle, "m"))
    IO.puts("#{Show.show(7)} | #{Show.show(:ok)} | #{Show.show(["a", "b"])} | #{Show.show(rect)}")
    IO.puts(Enum.join(Enum.map([1, 2], &Show.show(&1)), ", "))
  end
end

Protocols.main()
