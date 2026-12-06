defmodule Histogram do
  def render(counts) do
    max = counts |> Map.values() |> Enum.max()
    counts
    |> Enum.sort_by(fn {k, _} -> k end)
    |> Enum.map(fn {k, v} -> "#{k} #{String.duplicate("#", div(v * 10, max))}" end)
  end
end

defmodule SweepHistogram do
  def main do
    "hello world" |> String.graphemes() |> Enum.reject(&(&1 == " ")) |> Enum.frequencies() |> Histogram.render() |> Enum.each(&IO.puts/1)
  end
end

SweepHistogram.main()
