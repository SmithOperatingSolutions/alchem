# What [ ] reads, as Elixir's Access does: a keyword list's atom keys and a
# map's keys of any type, giving nil for a key that is not there. A list's
# elements are read with Enum.at, which gives nil past the end; a list is
# not indexed with [ ] (Elixir raises ArgumentError for it).
defmodule Main do
  def main() do
    kw = [a: 1, b: 2]
    IO.inspect(kw[:a])
    IO.inspect(kw[:c])
    numbered = %{0 => :zero, 1 => :one}
    IO.inspect(numbered[0])
    IO.inspect(numbered[7])
    named = %{"k" => 5}
    IO.inspect(named["k"])
    IO.inspect(named["missing"])
    atoms = %{x: 3}
    IO.inspect(atoms[:x])
    nested = %{a: %{b: 4}}
    IO.inspect(nested[:a][:b])
    xs = [10, 20, 30]
    i = 1
    IO.inspect(Enum.at(xs, 0))
    IO.inspect(Enum.at(xs, i))
    IO.inspect(Enum.at(xs, i + 1))
    IO.inspect(Enum.at(xs, 9))
    IO.inspect(elem({1, 2}, 1))
    pairs = Map.to_list(%{p: 1})
    IO.inspect(elem(Enum.at(pairs, 0), 1))
  end
end
Main.main()
