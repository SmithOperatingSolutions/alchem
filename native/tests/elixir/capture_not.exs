# ! of a capture's argument, &(!&1), over atoms that may be false or nil
# and over values that may be nil: true for false and nil, as Elixir's;
# and || and && whose right side is a capture's argument, &(a && &1).
defmodule Main do
  def main() do
    flags = [:a, nil, false, true]
    IO.inspect(Enum.reject(flags, &(!&1)))
    IO.inspect(Enum.filter(flags, &(!!&1)))
    IO.inspect(Enum.map(flags, &(!&1)))
    IO.inspect(Enum.count(flags, &(!&1)))
    IO.inspect(Enum.split_with(flags, &(!&1)))
    counts = [1, nil, 3]
    IO.inspect(Enum.map(counts, &(!&1)))
    IO.inspect(Enum.reject(counts, &(!&1)))
    IO.inspect(Enum.map(flags, &(!&1 && :none)))
    IO.inspect(Enum.map(counts, &(&1 || 0)))
    IO.inspect(Enum.map(counts, &(&1 || &1)))
    IO.inspect(Enum.map([1, 2, 3], &(rem(&1, 2) == 1 && &1)))
    IO.inspect(Enum.map(flags, &(true && &1)))
    IO.inspect(Enum.zip_with(counts, [nil, 2, nil], &(&1 || &2)))
  end
end
Main.main()
