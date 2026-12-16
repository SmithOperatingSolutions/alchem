defmodule Bearing do
  def angle(y, x), do: :math.atan2(y, x)
end
defmodule Main do
  def main do
    IO.inspect(Bearing.angle(0.0, -1.0))
    IO.inspect(Bearing.angle(-0.0, -1.0))
    IO.inspect(Bearing.angle(1.0, 0.0))
    IO.inspect(Bearing.angle(-1.0, 0.0))
    IO.inspect(Bearing.angle(1.0, 1.0))
    IO.inspect(Bearing.angle(-1.0, 1.0))
    IO.inspect(Bearing.angle(1.0, -1.0))
    IO.inspect(Bearing.angle(-1.0, -1.0))
  end
end
Main.main()
