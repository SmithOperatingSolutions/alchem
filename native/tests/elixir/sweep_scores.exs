defmodule Scores do
  def rank(scores) do
    scores
    |> Enum.sort_by(fn {_, s} -> s end, :desc)
    |> Enum.with_index(1)
    |> Enum.map(fn {{name, score}, i} -> "#{i}. #{name} (#{score})" end)
  end
  def average(scores), do: (scores |> Enum.map(&elem(&1, 1)) |> Enum.sum()) / length(scores)
  def above(scores, min), do: for({name, s} <- scores, s > min, do: name)
end

defmodule SweepScores do
  def main do
    scores = [{"ann", 82}, {"bob", 95}, {"cy", 67}]
    Enum.each(Scores.rank(scores), &IO.puts/1)
    IO.inspect(Scores.average(scores))
    IO.inspect(Scores.above(scores, 80))
    IO.inspect(Map.new(scores) |> Map.get("bob"))
    IO.inspect(Enum.unzip(scores))
    IO.inspect(Keyword.new([{:a, 1}, {:b, 2}]))
  end
end

SweepScores.main()
