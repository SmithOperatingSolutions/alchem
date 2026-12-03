defmodule Accumulators do
  def main() do
    words = ~w(apple banana cherry apple date banana apple)
    counts = Enum.reduce(words, %{}, fn w, acc -> Map.update(acc, w, 1, &(&1 + 1)) end)
    IO.inspect(counts)
    lengths = Enum.reduce(words, %{}, fn w, acc -> Map.put(acc, w, String.length(w)) end)
    IO.inspect(lengths)
    doubled = Enum.reduce([1, 2, 3], [], fn x, acc -> [x * 2 | acc] end)
    IO.inspect(doubled)
    pairs = Enum.reduce([{"a", 1}, {"b", 2}], %{}, fn {k, v}, acc -> Map.put(acc, k, v) end)
    IO.inspect(pairs)
    people = [%{name: "Ann", city: "Rome"}, %{name: "Bo", city: "Oslo"}]
    IO.inspect(Enum.map(people, & &1.name))
    IO.inspect(Enum.sort_by(people, & &1.city) |> Enum.map(&(&1.name)))
    IO.inspect(Enum.map([1, 2, 3], & &1))
    IO.inspect(String.split("a,b;c d", [",", ";", " "]))
    IO.puts(Enum.join(Enum.map(1..3, &"item#{&1}"), ", "))
  end
end

Accumulators.main()
