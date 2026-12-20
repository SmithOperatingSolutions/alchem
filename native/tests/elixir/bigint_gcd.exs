defmodule Main do
  @spec big(integer()) :: BigInt.t()
  def big(n), do: n

  def main do
    factor = big(2) ** 100 + 27
    IO.inspect(Integer.gcd(-factor * 17, factor * 19))
    IO.inspect(Integer.gcd(0, -factor))
    IO.inspect(Integer.gcd(big(0), 0))
    IO.inspect(Integer.gcd(factor * 7, -21))
    IO.inspect(Integer.gcd(big(-9223372036854775808), 0))
  end
end

Main.main()
