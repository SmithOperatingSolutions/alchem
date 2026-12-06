defmodule Stats do
  def mean([]), do: nil
  def mean(list), do: Enum.sum(list) / length(list)
  def median(list) do
    sorted = Enum.sort(list)
    n = length(sorted)
    mid = div(n, 2)
    if rem(n, 2) == 0, do: (Enum.at(sorted, mid - 1) + Enum.at(sorted, mid)) / 2, else: Enum.at(sorted, mid)
  end
  def mode(list) do
    list |> Enum.frequencies() |> Enum.max_by(fn {_, c} -> c end) |> elem(0)
  end
end

defmodule SweepStats do
  def main do
    IO.inspect(Stats.mean([1, 2, 3, 4]))
    IO.inspect(Stats.mean([]))
    IO.inspect(Stats.median([5, 1, 3]))
    IO.inspect(Stats.median([4, 1, 3, 2]))
    IO.inspect(Stats.mode([1, 2, 2, 3, 2]))
    {min, max} = Enum.min_max([3, 9, 1])
    IO.puts("#{min}..#{max}")
  end
end

SweepStats.main()
