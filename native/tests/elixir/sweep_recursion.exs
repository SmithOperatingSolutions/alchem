defmodule Timer do
  def countdown(0), do: IO.puts("liftoff")
  def countdown(n) when n > 0 do
    IO.puts(n)
    countdown(n - 1)
  end
  def fib(0), do: 0
  def fib(1), do: 1
  def fib(n), do: fib(n - 1) + fib(n - 2)
  def fact(n), do: Enum.reduce(1..n, 1, &*/2)
  def gcd(a, 0), do: a
  def gcd(a, b), do: gcd(b, rem(a, b))
end

defmodule SweepRecursion do
  def main do
    Timer.countdown(3)
    IO.inspect(Enum.map(0..10, &Timer.fib/1))
    IO.inspect(Timer.fact(10))
    IO.inspect(Timer.gcd(48, 18))
    IO.inspect(Integer.digits(1234) |> Enum.sum())
    IO.inspect(Integer.to_string(255, 16))
  end
end

SweepRecursion.main()
