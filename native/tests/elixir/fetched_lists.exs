# Fetches beside fetches, and options beside options, in one list or one
# map's values, each kept as Elixir writes it.
defmodule Main do
  def main() do
    m = Map.new([{:a, 1}])
    IO.inspect([Map.fetch(m, :a), Map.fetch(m, :b)])
    IO.inspect([Path.safe_relative("x") | [Path.safe_relative("/y")]])
    IO.inspect(%{x: Map.fetch(m, :a), y: Map.fetch(m, :z)})
    IO.inspect([Base.decode32("a"), Base.decode32("MZXW6===")])
    IO.inspect(Enum.map([:a, :b], fn k -> Map.fetch(m, k) end))
  end
end

Main.main()
