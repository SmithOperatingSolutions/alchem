# Elixir's functions that take a predicate test what it gives by
# truthiness: a function that gives an atom, a value that may be nil or
# any other value is taken, nil and false falsy and every other value
# truthy. A for's filter so too.
defmodule Main do
  def flag(n) do
    case rem(n, 3) do
      0 -> false
      1 -> nil
      _ -> :yes
    end
  end

  def half(n) do
    if rem(n, 2) == 0, do: div(n, 2), else: nil
  end

  def main() do
    atoms = [:a, nil, false, true, :b]
    maybe = [1, nil, 3, nil]
    ns = [1, 2, 3, 4, 5, 6]
    IO.inspect(Enum.filter(atoms, fn x -> x end))
    IO.inspect(Enum.reject(atoms, fn x -> x end))
    IO.inspect(Enum.filter(maybe, fn x -> x end))
    IO.inspect(Enum.filter(maybe, & &1))
    IO.inspect(Enum.reject(maybe, &(&1)))
    IO.inspect(Enum.filter(ns, &half/1))
    IO.inspect(Enum.filter(ns, &flag/1))
    IO.inspect(Enum.reject(ns, &flag(&1)))
    IO.inspect(Enum.filter(ns, fn n -> half(n) end))
    IO.inspect(Enum.filter(ns, fn n -> if n > 3, do: n end))
    IO.inspect(Enum.filter(["a", "", "b"], fn s -> s end))
    IO.inspect(Enum.count(atoms, fn x -> x end))
    IO.inspect(Enum.count(ns, &half/1))
    IO.inspect(Enum.any?(atoms, fn x -> x end))
    IO.inspect(Enum.any?([nil, false], fn x -> x end))
    IO.inspect(Enum.all?(atoms, fn x -> x end))
    IO.inspect(Enum.all?([:a, true], fn x -> x end))
    IO.inspect(Enum.all?(ns, &half/1))
    IO.inspect(Enum.find(ns, &half/1))
    IO.inspect(Enum.find(ns, 0, fn n -> flag(n) end))
    IO.inspect(Enum.find(atoms, fn x -> !x end))
    IO.inspect(Enum.find_index(ns, &flag/1))
    IO.inspect(Enum.take_while(atoms, fn x -> x end))
    IO.inspect(Enum.drop_while(ns, &half(&1 + 1)))
    IO.inspect(Enum.split_while(ns, &half(&1 + 1)))
    IO.inspect(Enum.split_with(ns, &flag/1))
    IO.inspect(Enum.uniq_by(ns, &half/1))
    IO.inspect(Stream.filter(ns, &half/1) |> Enum.to_list())
    IO.inspect(Stream.reject(atoms, fn x -> x end) |> Enum.to_list())
    IO.inspect(Stream.take_while(maybe, & &1) |> Enum.to_list())
    IO.inspect(Stream.drop_while(atoms, fn x -> x end) |> Enum.to_list())
    m = %{"a" => 1, "b" => 2, "c" => 3}
    IO.inspect(Map.filter(m, fn {_, v} -> half(v) end))
    IO.inspect(Map.reject(m, fn {_, v} -> half(v) end))
    kw = [a: 1, b: 2, c: 4]
    IO.inspect(Keyword.filter(kw, fn {_, v} -> half(v) end))
    IO.inspect(Keyword.reject(kw, fn {_, v} -> half(v) end))
    set = MapSet.new(ns)
    IO.inspect(MapSet.filter(set, &half/1) |> MapSet.to_list())
    IO.inspect(MapSet.reject(set, &flag/1) |> MapSet.to_list())
    pred = fn n -> flag(n) end
    IO.inspect(Enum.filter(ns, pred))
    IO.inspect(ns |> Enum.filter(&half/1) |> Enum.map(&(&1 * 10)))
    IO.inspect(Enum.filter(["a", ""], &String.first/1))
    IO.inspect(Enum.reject([[1], []], &List.first/1))
    IO.inspect(for x <- maybe, x, do: x)
    IO.inspect(for x <- atoms, x, do: x)
    IO.inspect(for n <- ns, half(n), do: n * 10)
  end
end
Main.main()
