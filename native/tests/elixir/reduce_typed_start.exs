# An empty accumulator a reduce starts from, given a function of the module
# whose accumulator is written with its type and read in its body.
defmodule Main do
  def record(n, counts), do: Map.put(counts, n, Map.get(counts, n, 0) + n)

  def bump(n, counts) do
    seen = map_size(counts)
    Map.put(counts, rem(n, 3), seen)
  end

  def push(n, items), do: [n * Enum.count(items) | items]

  def main() do
    IO.inspect(Enum.reduce([1, 2, 2, 3], %{}, &record/2))
    IO.inspect(Enum.reduce([1, 2, 3, 4], %{}, &bump/2))
    IO.inspect([1, 2, 3] |> Enum.reduce([], &push/2))
  end
end

Main.main()
