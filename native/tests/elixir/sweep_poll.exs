defmodule Poll do
  def tally(votes), do: Enum.reduce(votes, %{}, fn v, acc -> Map.update(acc, v, 1, &(&1 + 1)) end)
  def winner(tally) do
    {choice, _} = Enum.max_by(tally, fn {_, n} -> n end)
    choice
  end
  def percent(tally, choice) do
    total = tally |> Map.values() |> Enum.sum()
    Float.round(Map.get(tally, choice, 0) * 100 / total, 1)
  end
end

defmodule SweepPoll do
  def main do
    t = Poll.tally(~w(a b a c a b))
    IO.inspect(Poll.winner(t))
    IO.inspect(Poll.percent(t, "a"))
    IO.inspect(Poll.percent(t, "z"))
  end
end

SweepPoll.main()
