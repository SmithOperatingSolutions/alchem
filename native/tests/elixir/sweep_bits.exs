defmodule Bits do
  def to_binary(0), do: "0"
  def to_binary(n), do: Integer.to_string(n, 2)
  def popcount(n), do: n |> Integer.digits(2) |> Enum.sum()
  def even?(n), do: rem(n, 2) == 0
end

defmodule SweepBits do
  def main do
    IO.puts(Bits.to_binary(10))
    IO.inspect(Bits.popcount(255))
    IO.inspect(Enum.filter(1..10, &Bits.even?/1))
    IO.inspect(Integer.parse("ff", 16))
  end
end

SweepBits.main()
