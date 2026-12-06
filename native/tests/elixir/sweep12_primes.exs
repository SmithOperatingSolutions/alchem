defmodule Prime do
  def primes(n), do: Enum.filter(2..n, &prime?/1)
  def prime?(2), do: true
  def prime?(n) when rem(n, 2) == 0, do: false
  def prime?(n), do: Enum.all?(3..max(3, trunc(:math.sqrt(n)))//2, fn d -> d == n or rem(n, d) != 0 end)
end

defmodule Sweep12Primes do
  def main do
    IO.inspect(Prime.primes(50))
    IO.inspect(Enum.take_while(Stream.iterate(2, &(&1 + 1)) |> Stream.filter(&Prime.prime?/1), &(&1 < 30)))
  end
end

Sweep12Primes.main()
