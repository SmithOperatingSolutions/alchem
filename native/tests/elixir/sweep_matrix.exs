defmodule Matrix do
  def transpose(rows), do: rows |> Enum.zip() |> Enum.map(&Tuple.to_list/1)
  def multiply(a, b) do
    cols = transpose(b)
    for row <- a, do: for(col <- cols, do: Enum.zip(row, col) |> Enum.map(fn {x, y} -> x * y end) |> Enum.sum())
  end
  def identity(n), do: for(i <- 1..n, do: for(j <- 1..n, do: if(i == j, do: 1, else: 0)))
end

defmodule SweepMatrix do
  def main do
    m = [[1, 2], [3, 4]]
    IO.inspect(Matrix.transpose(m))
    IO.inspect(Matrix.multiply(m, Matrix.identity(2)))
    IO.inspect(Matrix.multiply(m, m))
  end
end

SweepMatrix.main()
