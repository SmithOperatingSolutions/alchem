defmodule Main do
  @spec big(integer()) :: BigInt.t()
  def big(n), do: n

  def main do
    a = big(2) ** 100
    b = big(2) ** 99
    same = b + b
    m = %{a => "large", -a => "negative", big(3) => "small"}
    IO.inspect(Map.fetch!(m, same))
    IO.inspect(Map.get(m, -same))
    IO.inspect(Map.keys(m))
    IO.inspect(Map.put(m, same, "updated"))
    IO.inspect(Map.delete(m, same))
    keys = MapSet.new([a, same, b, -a, big(3)])
    IO.inspect(MapSet.size(keys))
    IO.inspect(MapSet.put(keys, same) == keys)
    IO.inspect(MapSet.member?(keys, big(4)))
    IO.inspect(Map.get(Map.new([{a, 1}, {same, 2}]), a))
    IO.inspect(m[same])
    IO.inspect(Map.has_key?(m, b))
    IO.inspect(Map.get(%{a => 1, b => 2}, big(2) ** 100))
    IO.inspect(MapSet.member?(keys, same))
    IO.inspect(MapSet.member?(MapSet.delete(keys, a), same))
    IO.inspect(MapSet.to_list(keys))
    IO.inspect(Map.get(%{{a, 2} => true}, {same, 2}))
  end
end

Main.main()
