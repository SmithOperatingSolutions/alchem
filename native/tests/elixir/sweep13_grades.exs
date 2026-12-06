defmodule Score2 do
  def grade(scores) do
    scores
    |> Enum.map(fn {name, s} -> {name, Enum.sum(s) / length(s)} end)
    |> Enum.sort_by(fn {_, avg} -> avg end, :desc)
    |> Enum.map(fn {name, avg} -> "#{name}: #{Float.round(avg, 1)}" end)
  end
end

defmodule Sweep13Grades do
  def main do
    Score2.grade([{"ann", [90, 85]}, {"bob", [70, 75, 80]}]) |> Enum.each(&IO.puts/1)
  end
end

Sweep13Grades.main()
