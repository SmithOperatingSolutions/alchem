defmodule Matrix do
  def transpose(rows), do: rows |> Enum.zip() |> Enum.map(&Tuple.to_list/1)
  def mul(a, b) do
    bt = transpose(b)
    for row <- a do
      for col <- bt do
        Enum.zip(row, col) |> Enum.map(fn {x, y} -> x * y end) |> Enum.sum()
      end
    end
  end
end

defmodule Sweep11Matrix do
  def main do
    IO.inspect(Matrix.transpose([[1, 2, 3], [4, 5, 6]]))
    IO.inspect(Matrix.mul([[1, 2], [3, 4]], [[5, 6], [7, 8]]))
  end
end

Sweep11Matrix.main()
