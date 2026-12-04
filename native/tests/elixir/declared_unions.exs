defmodule Shapes do
  @type shape :: {:circle, integer} | {:rect, integer, integer} | :dot

  def area(shape) do
    case shape do
      {:circle, r} -> 3 * r * r
      {:rect, w, h} -> w * h
      :dot -> 0
    end
  end
end

defmodule Main do
  def main do
    IO.inspect(Shapes.area({:circle, 2}))
    IO.inspect(Shapes.area({:rect, 2, 3}))
    IO.inspect(Shapes.area(:dot))
  end
end

Main.main()
