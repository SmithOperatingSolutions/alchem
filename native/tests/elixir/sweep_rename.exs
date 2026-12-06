defmodule Score do
  defstruct name: "", points: 0
end
defmodule Board do
  def top(scores, n), do: scores |> Enum.sort_by(& &1.points, :desc) |> Enum.take(n)
  def rename(scores, from, to), do: Enum.map(scores, fn %Score{name: ^from} = s -> %{s | name: to}; s -> s end)
end
defmodule SweepRename do
  def main do
    scores = [%Score{name: "a", points: 3}, %Score{name: "b", points: 9}, %Score{name: "c", points: 5}]
    IO.inspect(Board.top(scores, 2) |> Enum.map(& &1.name))
    IO.inspect(Board.rename(scores, "a", "z") |> Enum.map(& &1.name))
  end
end

SweepRename.main()
