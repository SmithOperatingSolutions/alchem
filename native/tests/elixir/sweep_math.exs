defmodule Math do
  def fib(0), do: 0
  def fib(1), do: 1
  def fib(n) when n > 1, do: fib(n - 1) + fib(n - 2)
  def fact(n), do: Enum.reduce(1..n, 1, &*/2)
  def primes(limit) do
    for n <- 2..limit, Enum.all?(2..max(2, trunc(:math.sqrt(n))), fn d -> d == n or rem(n, d) != 0 end), do: n
  end
  def gcd(a, 0), do: a
  def gcd(a, b), do: gcd(b, rem(a, b))
end

defmodule SweepMath do
  def main do
    IO.inspect(Enum.map(0..10, &Math.fib/1))
    IO.inspect(Math.fact(10))
    IO.inspect(Math.primes(30))
    IO.inspect(Math.gcd(48, 18))
    IO.inspect(:math.pow(2, 10))
    IO.inspect(div(17, 5))
    IO.inspect(rem(-7, 3))
    IO.inspect(Integer.pow(2, 20))
  end
end

SweepMath.main()
