defmodule Sweep11Tasks do
  def main do
    results = 1..5 |> Enum.map(fn i -> Task.async(fn -> i * i end) end) |> Enum.map(&Task.await/1)
    IO.inspect(results)
    s = Stream.iterate(1, &(&1 * 2)) |> Stream.take_while(&(&1 < 100)) |> Enum.to_list()
    IO.inspect(s)
    IO.inspect(Enum.chunk_every([1, 2, 3, 4, 5], 2))
    IO.inspect(Enum.chunk_every([1, 2, 3, 4, 5], 2, 1, :discard))
  end
end

Sweep11Tasks.main()
