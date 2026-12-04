defmodule Rebinding do
  def step(n) do
    n = n * 2
    n = n + 1
    n
  end

  def total(map) do
    Enum.reduce(Map.values(map), 0, fn v, acc -> v + acc end)
  end

  def pick(get, filter) do
    Enum.filter(get, fn x -> x > filter end)
  end

  def main do
    x = 1
    f = fn -> x end
    x = x + 10
    IO.inspect({x, f.()})
    x = "now text #{x}"
    IO.puts(x)
    y = 5
    case 7 do
      y -> IO.inspect(y)
    end
    IO.inspect(y)
    z = 3
    z = 4
    ^z = 4
    IO.inspect(step(z))
    if z > 0 do
      z = z * 100
      IO.inspect(z)
    end
    IO.inspect(z)
    list = Enum.map([1, 2, 3], fn z -> z + 1 end)
    IO.inspect(list)
    total = Enum.reduce(list, 0, fn x, acc -> acc + x end)
    IO.puts("total #{total} and x #{x}")
    map = %{a: 1, b: 2}
    IO.inspect(total(map))
    length = 3
    IO.inspect(length + length([1, 2]))
    {put, concat} = {[1, 5, 9], 4}
    IO.inspect(pick(put, concat))
    reduce = Enum.map([1, 2], fn map -> map * 10 end)
    IO.inspect(reduce)
    updated = %{map | a: 7}
    IO.inspect({updated.a, updated.b})
    IO.puts("map has #{map_size(map)} keys")
  end
end

Rebinding.main()
