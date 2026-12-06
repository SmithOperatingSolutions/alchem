defmodule Words do
  def count(text) do
    text
    |> String.downcase()
    |> String.replace(~r/[^a-z\s]/, "")
    |> String.split()
    |> Enum.reduce(%{}, fn w, acc -> Map.update(acc, w, 1, &(&1 + 1)) end)
  end
  def top(counts, n) do
    counts |> Enum.sort_by(fn {w, c} -> {-c, w} end) |> Enum.take(n)
  end
end

defmodule SweepCounts do
  def main do
    counts = Words.count("The cat and the hat. The end!")
    IO.inspect(Words.top(counts, 2))
    IO.inspect(Map.get(counts, "the"))
    IO.inspect(Map.get(counts, "dog", 0))
    IO.inspect(counts |> Map.keys() |> Enum.sort())
  end
end

SweepCounts.main()
