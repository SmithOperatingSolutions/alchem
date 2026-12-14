# ! of a capture's argument, &(!&1), over atoms that may be false or nil
# and over values that may be nil: true for false and nil, as Elixir's.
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
  end
end
Main.main()
