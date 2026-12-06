defmodule Stats do
  def mean(xs), do: Enum.sum(xs) / length(xs)
  def median(xs) do
    s = Enum.sort(xs)
    n = length(s)
    if rem(n, 2) == 1, do: Enum.at(s, div(n, 2)), else: (Enum.at(s, div(n, 2) - 1) + Enum.at(s, div(n, 2))) / 2
  end
  def mode(xs), do: xs |> Enum.frequencies() |> Enum.max_by(fn {_, c} -> c end) |> elem(0)
end

defmodule Sweep12Stats do
  def main do
    xs = [3, 1, 4, 1, 5, 9, 2, 6]
    IO.inspect(Stats.mean(xs))
    IO.inspect(Stats.median(xs))
    IO.inspect(Stats.mode(xs))
    IO.inspect(Stats.median([1, 2, 3]))
  end
end

Sweep12Stats.main()
