

defmodule SweepWords do
  def main do
    text = "the quick brown fox jumps over the lazy dog the end"
    counts =
      text
      |> String.split()
      |> Enum.reduce(%{}, fn word, acc -> Map.update(acc, word, 1, &(&1 + 1)) end)
    IO.inspect(counts["the"])
    top = counts |> Enum.sort_by(fn {w, c} -> {-c, w} end) |> Enum.take(3)
    IO.inspect(top)
    IO.inspect(Enum.frequencies(String.graphemes("hello")))
    IO.inspect(text |> String.split() |> Enum.map(&String.length/1) |> Enum.max())
    IO.inspect(Enum.zip(["a", "b"], [1, 2]) |> Map.new())
    IO.inspect(Enum.chunk_every([1, 2, 3, 4, 5], 2))
    IO.inspect(Enum.with_index(["a", "b"]))
    IO.inspect(for x <- 1..3, y <- 1..3, x < y, do: {x, y})
  end
end

SweepWords.main()
