defmodule Grade do
  def letter(score) when score >= 90, do: "A"
  def letter(score) when score >= 80, do: "B"
  def letter(score) when score >= 70, do: "C"
  def letter(_), do: "F"
  def summary(scores) do
    avg = Enum.sum(scores) / length(scores)
    %{average: Float.round(avg, 1), best: Enum.max(scores), letter: letter(avg)}
  end
end

defmodule SweepGrades do
  def main do
    s = Grade.summary([92, 85, 71, 64])
    IO.puts("avg #{s.average} best #{s.best} letter #{s.letter}")
    IO.inspect(Enum.map([95, 82, 50], &Grade.letter/1))
    students = [%{name: "ann", score: 91}, %{name: "bob", score: 78}]
    for %{name: n, score: sc} <- students, do: IO.puts("#{n}: #{Grade.letter(sc)}")
    top = Enum.max_by(students, & &1.score)
    IO.puts(top.name)
    IO.inspect(Enum.sort_by(students, & &1.score, :desc) |> Enum.map(& &1.name))
    IO.inspect((7 - 2) * 3 / 2)
    IO.inspect((7 + 2) / (7 - 2))
  end
end

SweepGrades.main()
