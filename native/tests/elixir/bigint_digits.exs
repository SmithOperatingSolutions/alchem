defmodule Main do
  @spec big(integer()) :: BigInt.t()
  def big(n), do: n

  @spec decimal(list(integer())) :: BigInt.t()
  def decimal(ds), do: Integer.undigits(ds)

  @spec hex(list(integer())) :: BigInt.t()
  def hex(ds), do: Integer.undigits(ds, 16)

  def main do
    n = big(2) ** 90 + 15
    IO.inspect(Integer.digits(-n))
    IO.inspect(Integer.digits(n, 16))
    IO.inspect(Integer.digits(big(0), 2))
    IO.inspect(Integer.digits(n, 9223372036854775807))
    IO.inspect(decimal(Integer.digits(n)))
    IO.inspect(hex(Integer.digits(-n, 16)))
    IO.inspect(decimal([-1, 2]))
  end
end

Main.main()
