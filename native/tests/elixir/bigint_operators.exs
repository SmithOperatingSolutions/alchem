defmodule Main do
  # Integers past 64 bits: a value given the type BigInt.t() keeps Elixir's
  # arithmetic, whatever its size, through the operators themselves.

  @spec big(integer()) :: BigInt.t()
  def big(n), do: n

  @spec two_to(integer()) :: BigInt.t()
  def two_to(n), do: big(2) ** n

  @spec factorial(integer()) :: BigInt.t()
  def factorial(0), do: 1
  def factorial(n), do: n * factorial(n - 1)

  @spec fib(integer(), BigInt.t(), BigInt.t()) :: BigInt.t()
  def fib(0, a, _), do: a
  def fib(n, a, b), do: fib(n - 1, b, a + b)

  @spec digit_sum(BigInt.t()) :: BigInt.t()
  def digit_sum(n) do
    if n < 10 do
      n
    else
      rem(n, 10) + digit_sum(div(n, 10))
    end
  end

  @spec collatz(BigInt.t(), integer()) :: integer()
  def collatz(1, steps), do: steps

  def collatz(n, steps) do
    if rem(n, 2) == 0 do
      collatz(div(n, 2), steps + 1)
    else
      collatz(3 * n + 1, steps + 1)
    end
  end

  @spec around(integer()) :: :ok
  def around(e) do
    p = two_to(e)
    IO.puts("2**#{e}: #{p - 1} #{p} #{p + 1} #{-p} #{-p - 1}")
    IO.puts("  sums: #{p - 1 + (p - 1)} #{p + p} #{p - 1 - p} #{-p + (p - 1)} #{1 - p}")
    IO.puts("  products: #{(p + 1) * (p - 1)} #{p * p} #{-p * p} #{(p - 1) * (p - 1) * (p - 1)}")
    IO.puts("  div: #{div(p * p + 1, p - 1)} #{div(p * p, -p)} #{div(-p * p - 1, p + 1)} #{div(p - 1, p)}")
    IO.puts("  rem: #{rem(p * p + 1, p - 1)} #{rem(p * p, -p)} #{rem(-p * p - 1, p + 1)} #{rem(p - 1, p)}")
    :ok
  end

  @spec divided(BigInt.t(), BigInt.t()) :: :ok
  def divided(a, b) do
    IO.puts("#{a} by #{b}: #{div(a, b)} and #{rem(a, b)}; #{div(-a, b)} and #{rem(-a, b)}; #{div(a, -b)} and #{rem(a, -b)}; #{div(-a, -b)} and #{rem(-a, -b)}")
    :ok
  end

  @spec ordered(BigInt.t(), BigInt.t()) :: :ok
  def ordered(a, b) do
    IO.puts("#{a} #{b}: #{a < b} #{a <= b} #{a == b} #{a != b} #{a >= b} #{a > b} #{max(a, b)} #{min(a, b)}")
    :ok
  end

  def part1() do
    Enum.each([29, 30, 31, 59, 60, 61, 62, 63, 64, 65, 89, 90, 91, 120, 121], &around/1)
  end

  def part2() do
    divided(7, 2)
    divided(two_to(64) + 7, 2)
    divided(two_to(64) + 7, two_to(32) + 1)
    divided(two_to(200) - 1, two_to(100) + 1)
    divided(two_to(200) - 1, two_to(90))
    divided(two_to(63), two_to(63))
    divided(two_to(63) - 1, two_to(63))
    divided(two_to(100), two_to(101))
    divided(factorial(40), factorial(20) + 1)
    divided(12_345_678_901_234_567_890_123_456_789, 1_000_000_007)
    divided(3 * two_to(90) - 1, two_to(60) - 1)
  end

  def part3() do
    ordered(0, 0)
    ordered(two_to(63), two_to(63) - 1)
    ordered(-two_to(63), -two_to(63) - 1)
    ordered(two_to(64), -two_to(64))
    ordered(two_to(100), two_to(100))
    ordered(two_to(100), two_to(100) + 1)
    ordered(-two_to(100), -two_to(100) - 1)
    ordered(two_to(90), two_to(120))
    ordered(5, two_to(70))
    ordered(-5, -two_to(70))
    values = [two_to(70), big(3), -two_to(70), two_to(63), big(-9), -two_to(63), two_to(63) - 1, big(0), two_to(200)]
    IO.inspect(Enum.sort(values))
    IO.inspect(Enum.sort(values, :desc))
    IO.inspect(Enum.max(values))
    IO.inspect(Enum.min(values))
    IO.inspect(Enum.sum(values))
    IO.inspect(Enum.product([two_to(40), big(-3), two_to(41) - 1]))
    IO.inspect(Enum.uniq([two_to(64), big(4) ** 32, two_to(32) * two_to(32), two_to(65) - two_to(64), big(1)]))
    IO.inspect(Enum.member?(values, two_to(64) - two_to(63)))
    IO.inspect(Enum.filter(values, fn v -> v > two_to(63) - 1 or v < -two_to(63) end))
  end

  def part4() do
    n = factorial(25)
    IO.inspect(n)
    IO.inspect(-n)
    IO.inspect([n, big(1), -n])
    IO.inspect({n, "text", big(7)})
    IO.inspect(%{"small" => big(1), "large" => n})
    IO.inspect([{big(1), n}, {n, big(1)}], label: "pairs")
    IO.inspect(Enum.map(20..32, &factorial/1))
    IO.puts(inspect(n) <> " " <> to_string(n) <> " " <> Integer.to_string(n) <> " #{n}")
    IO.puts(inspect([two_to(64)]) <> inspect({two_to(64), :ok}) <> inspect(%{k: two_to(64)}))
    IO.puts(n)
    IO.puts(two_to(64) - two_to(64))
  end

  def part5() do
    a = 123_456_789_012_345_678_901_234_567_890
    b = -99_999_999_999_999_999_999
    IO.puts(a + b)
    IO.puts(a * b)
    IO.puts(a - 1)
    IO.puts(1 - a)
    IO.puts(div(a, 7) + rem(a, 7))
    IO.puts(a == 123_456_789_012_345_678_901_234_567_890)
    IO.puts(a + 0 == a and a * 1 == a and a - a == 0)
    IO.puts(18_446_744_073_709_551_616 == two_to(64))
    IO.puts(9_223_372_036_854_775_807 + big(1))
    IO.puts(big(9_223_372_036_854_775_807) * 9_223_372_036_854_775_807)
    IO.puts(big(-9_223_372_036_854_775_808) - 1)
    IO.puts(abs(big(-9_223_372_036_854_775_808)))
    IO.puts(-big(-9_223_372_036_854_775_808))
    IO.puts(div(big(-9_223_372_036_854_775_808), -1))
    IO.puts(two_to(64) - two_to(64) + 5)
    IO.puts(div(two_to(130), two_to(70)))
  end

  def part6() do
    IO.puts(big(0) ** 0)
    IO.puts(big(0) ** 5)
    IO.puts(big(1) ** 1000)
    IO.puts(big(-1) ** 1001)
    IO.puts(big(-1) ** 1000)
    IO.puts(big(-2) ** 63)
    IO.puts(big(-2) ** 64)
    IO.puts(big(3) ** 100)
    IO.puts(big(10) ** 40 + 1)
    IO.puts(Integer.pow(big(7), 77))
    IO.puts((two_to(64) + 1) ** 3)
    IO.puts(factorial(30))
    IO.puts(fib(300, 0, 1))
    IO.puts(digit_sum(factorial(100)))
    IO.puts(collatz(two_to(70) + 1, 0))
  end

  def part7() do
    try do
      IO.puts(div(two_to(70), big(0)))
    rescue
      e in ArithmeticError -> IO.puts("div: " <> Exception.message(e))
    end

    try do
      IO.puts(rem(two_to(70), big(0)))
    rescue
      e in ArithmeticError -> IO.puts("rem: " <> Exception.message(e))
    end

    try do
      IO.puts(two_to(4_194_240))
    rescue
      e in SystemLimitError -> IO.puts("power: " <> Exception.message(e))
    end

    try do
      IO.puts(Integer.pow(big(2), -1))
    rescue
      e in ArithmeticError -> IO.puts("power: " <> Exception.message(e))
    end
  end

  def main() do
    part1()
    part2()
    part3()
    part4()
    part5()
    part6()
    part7()
    x = two_to(6150)
    y = two_to(6101)
    IO.inspect((x - 1) * (y + 3) == two_to(12251) + 3 * x - y - 3)
    IO.inspect(-x * y == -two_to(12251))
    IO.inspect((x + 1) * (x - 1) == two_to(12300) - 1)
  end
end

Main.main()
