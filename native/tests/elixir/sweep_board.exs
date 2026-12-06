defmodule Board do
  def new(n), do: for(r <- 1..n, c <- 1..n, into: %{}, do: {{r, c}, :empty})
  def place(board, pos, mark), do: Map.put(board, pos, mark)
  def row(board, n, r), do: for(c <- 1..n, do: Map.get(board, {r, c}))
  def winner?(board, n, mark) do
    rows = for r <- 1..n, do: Enum.all?(row(board, n, r), &(&1 == mark))
    Enum.any?(rows)
  end
end

defmodule SweepBoard do
  def main do
    b = Board.new(3) |> Board.place({1, 1}, :x) |> Board.place({1, 2}, :x) |> Board.place({1, 3}, :x)
    IO.inspect(Board.row(b, 3, 1))
    IO.inspect(Board.winner?(b, 3, :x))
    IO.inspect(Board.winner?(b, 3, :o))
    IO.inspect(map_size(b))
  end
end

SweepBoard.main()
