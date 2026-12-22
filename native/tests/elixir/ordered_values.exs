# Values put in order by a module's compare/2, BigInts and numbers of both
# kinds, max and min of two types and from nil, and folds that start from 0.
defmodule OrderedValues do
  defmodule Card do
    defstruct rank: 0, suit: ""
    def compare(a, b) do
      cond do
        a.rank < b.rank -> :lt
        a.rank > b.rank -> :gt
        true -> :eq
      end
    end
  end

  def best([], top), do: top
  def best([n | rest], top), do: best(rest, max(n, top))
  def least([], low), do: low
  def least([n | rest], low), do: least(rest, min(low, n))

  def by_module() do
    days = [~D[2026-03-01], ~D[2025-12-31], ~D[2026-01-05]]
    IO.inspect(Enum.sort(days, Date))
    IO.inspect(days |> Enum.sort({:desc, Date}) |> hd())
    IO.inspect({Enum.max(days, Date), Enum.min(days, Date), Enum.min_max(days, Date)})
    trips = [{"Oslo", ~D[2026-03-01]}, {"Rome", ~D[2025-12-31]}]
    IO.inspect(Enum.sort_by(trips, &elem(&1, 1), Date) |> Enum.map(&elem(&1, 0)))
    IO.inspect({Enum.max_by(trips, &elem(&1, 1), Date), Enum.min_by(trips, &elem(&1, 1), Date)})
    IO.inspect(Enum.min_max_by(trips, &elem(&1, 1), Date))
    cards = [%Card{rank: 3, suit: "a"}, %Card{rank: 1, suit: "b"}, %Card{rank: 3, suit: "c"}]
    IO.inspect(Enum.sort(cards, Card) |> Enum.map(& &1.suit))
    IO.inspect(Enum.sort(cards, {:desc, Card}) |> Enum.map(& &1.suit))
    IO.inspect({Enum.max(cards, Card).suit, Enum.min(cards, Card).suit})
    IO.inspect(Enum.sort(["1.10.0", "1.2.0"], Version))
  end

  def by_size() do
    big = 100_000_000_000_000_000_000
    IO.inspect(Enum.min_max([big, 3, big * 2]))
    held = [{"a", big}, {"b", 1}, {"c", big * 2}]
    IO.inspect({Enum.max_by(held, &elem(&1, 1)), Enum.min_by(held, &elem(&1, 1))})
    IO.inspect(Enum.sort_by(held, &elem(&1, 1), :desc) |> Enum.map(&elem(&1, 0)))
    IO.inspect({Enum.sum_by(held, &elem(&1, 1)), Enum.min_max_by(held, &elem(&1, 1))})
    r = big..(big + 10)//3
    {first, rest} = Range.split(r, 2)
    IO.inspect({Enum.to_list(first), Enum.to_list(rest), Enum.to_list(Range.shift(r, -1))})
    IO.inspect({Range.disjoint?(r, (big + 1)..(big + 2)), Range.disjoint?(r, (big + 3)..big//-1), Range.disjoint?(1..3, r), Range.disjoint?(r, 1..3)})
    IO.inspect(Enum.to_list(Range.shift(1..5//2, big)))
    IO.inspect({Enum.product_by(held, &elem(&1, 1)), Enum.product_by([1, 2.5], & &1), Enum.product_by([2, 3], &(&1 * 2))})
  end

  def numbers() do
    IO.inspect({max(1, 2.0), max(3, 2.0), min(1, 2.0), max(2, 2.0), max(2.0, 2)})
    IO.inspect({max(:a, "b"), max(nil, 3), min(nil, 3), max(nil, "a")})
    IO.inspect(max(0, 1.5) * 2)
    IO.inspect({Enum.product([1.5, 2]), Enum.product([2, 3]), Enum.min_max([2, 2.0, 1, 1.0])})
    IO.inspect({Enum.max_by([1, 2.5, 0.5], & &1), Enum.sort_by([1, 2.5, 0.5], & &1), Enum.sum_by([1, 2.5], & &1)})
    IO.inspect([1.5, 2] |> Stream.map(& &1) |> Enum.product())
    IO.inspect({best([1, 3, 2], nil), least([2.5, 3.5, 2.25], nil), best([], nil)})
    case least([2.5, 1.5], nil) do
      nil -> IO.puts("none")
      n -> IO.inspect(n + 1)
    end
    IO.inspect({Enum.reduce([1, 3], nil, &max/2), Enum.reduce([3, 1], nil, fn n, low -> min(n, low) end)})
    IO.inspect({Enum.reduce([1.5, 2.5], 0, &max/2), Enum.reduce([1, 2.5], 0, fn n, sum -> n + sum end), Enum.reduce([1, 2], 0, fn n, sum -> sum + n / 2 end)})
    IO.inspect({Enum.reduce(["a"], [], &[&1 | &2]), Enum.reduce([1, 2], [], &[&1 | &2])})
    IO.inspect({Enum.min_max_by(Enum.take(["a"], 0), &String.length/1, fn -> {"none", "none"} end), Enum.min_max_by(["bb", "a"], &String.length/1, fn -> {"none", "none"} end)})
    IO.inspect({Enum.min_max([], fn -> {0, 0} end), Enum.min_max(["bb", "a"], &(String.length(&1) < String.length(&2)))})
  end

  def main() do
    by_module()
    by_size()
    numbers()
  end
end

OrderedValues.main()
