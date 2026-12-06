defmodule Matrix2 do
  def identity(n), do: for i <- 0..(n - 1), do: for(j <- 0..(n - 1), do: if(i == j, do: 1, else: 0))
  def trace(m), do: m |> Enum.with_index() |> Enum.map(fn {row, i} -> Enum.at(row, i) end) |> Enum.sum()
end

defmodule Sweep13Identity do
  def main do
    IO.inspect(Matrix2.identity(3))
    IO.inspect(Matrix2.trace([[1, 2], [3, 4]]))
  end
end

Sweep13Identity.main()
