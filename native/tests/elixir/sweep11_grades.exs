defmodule Grades do
  def letter(score) do
    cond do
      score >= 90 -> "A"
      score >= 80 -> "B"
      score >= 70 -> "C"
      true -> "F"
    end
  end
end

defmodule Sweep11Grades do
  def main do
    scores = %{"ann" => 95, "bob" => 72, "cy" => 50}
    scores
    |> Enum.sort()
    |> Enum.each(fn {name, s} -> IO.puts("#{String.pad_trailing(name, 5)}#{Grades.letter(s)}") end)
    by = Enum.group_by(scores, fn {_, s} -> Grades.letter(s) end, fn {n, _} -> n end)
    IO.inspect(by)
  end
end

Sweep11Grades.main()
