defmodule Shape do
  defstruct kind: :circle, size: 1.0
end

defprotocol Area do
  def area(shape)
end

defimpl Area, for: Shape do
  def area(s) do
    case s.kind do
      :circle -> 3.0 * s.size * s.size
      _ -> s.size * s.size
    end
  end
end

defimpl Area, for: Integer do
  def area(n) do
    n * 1.0
  end
end

defmodule TopProtocols do
  def main() do
    IO.inspect(Area.area(%Shape{kind: :circle, size: 2.0}))
    IO.inspect(Area.area(%Shape{kind: :square, size: 3.0}))
    IO.inspect(Area.area(4))
  end
end

TopProtocols.main()
