defmodule Pipeline do
  def run(input) do
    input
    |> Enum.filter(&is_integer/1)
    |> Enum.map(&(&1 * 2))
    |> Enum.chunk_every(2)
    |> Enum.map(&Enum.sum/1)
  end
  def describe(list) do
    case list do
      [] -> "empty"
      [x] -> "one: #{x}"
      [x, y] -> "two: #{x}, #{y}"
      [x | rest] -> "many: #{x} and #{length(rest)} more"
    end
  end
end

defmodule SweepPipeline do
  def main do
    IO.inspect(Pipeline.run([1, 2, 3, 4, 5]))
    IO.puts(Pipeline.describe([]))
    IO.puts(Pipeline.describe([7]))
    IO.puts(Pipeline.describe([7, 8]))
    IO.puts(Pipeline.describe([7, 8, 9, 10]))
    IO.inspect(Enum.with_index(["a", "b"]) |> Enum.map(fn {v, i} -> "#{i}:#{v}" end))
    IO.inspect(Enum.group_by(1..6, &rem(&1, 3)) |> Enum.sort())
    IO.inspect(Enum.dedup([1, 1, 2, 2, 3, 1]) |> Enum.uniq())
  end
end

SweepPipeline.main()
