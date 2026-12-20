defmodule Main do
  @spec big(integer()) :: BigInt.t()
  def big(n), do: n

  def main do
    a = big(2) ** 80
    r = a..(a + 8)//3
    IO.inspect({r.first, r.last, r.step})
    IO.inspect(Enum.to_list(r))
    IO.inspect(Enum.to_list((a + 2)..a))
    IO.inspect(Enum.to_list(a..(a - 9)//2))
    IO.inspect(Enum.take(0..a, 3))
    IO.inspect(Enum.map(Range.new(a, a + 1), fn n -> n - a end))
    IO.inspect(Enum.to_list(Range.new(a, -a, -a)))
    IO.inspect({Range.size(r), Range.size(-a..a)})
    IO.inspect({a + 6 in r, a + 7 not in r, Enum.member?(r, a + 8)})
    IO.inspect(Enum.to_list(r))
    IO.inspect(Range.to_list(r))
    IO.inspect(Enum.count(r))
    IO.inspect(Enum.sum(r))
    IO.inspect(Enum.product(r))
    IO.inspect(for n <- r, do: n - a)
    IO.inspect(Enum.to_list(-2..big(2)))
  end
end

Main.main()
