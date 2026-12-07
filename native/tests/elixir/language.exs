defmodule Language do
  defp check(true), do: :ok
  defp check(false), do: raise("assertion failed")

  def factorial(n) do
    if n <= 1 do
      1
    else
      n * factorial(n - 1)
    end
  end

  def label(ready) do
    if ready do
      "ready"
    else
      "waiting"
    end
  end

  def mark(text, value) do
    IO.puts(text)
    value
  end

  def sum(a, b), do: a + b
  def positive(n), do: n > 0

  def main() do
    count = 2 + 3 * 4
    ready = count > 0 and not false
    check(count == 14)
    check((2 + 3) * 4 == 20)
    check(div(20, 3) == 6)
    check(div(-20, 3) == -6)
    check(rem(-20, 3) == -2)
    check(factorial(5) == 120)
    check(forward(3) == 6)
    check((false and div(1, 0) == 1) or true)
    check(true or div(1, 0) == 1)

    if ready do
      local = label(ready)
      IO.puts(local)
      if count == 14, do: IO.puts("nested"), else: IO.puts("bad")
    else
      IO.puts("bad")
    end

    if false, do: IO.puts("bad")
    check(label(false) == "waiting")
    check(positive(4))
    check(not positive(-1))
    check(sum(mark("left", 1), mark("right", 2)) == 3)
    check(10 - 3 - 2 == 5)
    check(div(div(20, 2), 2) == 5)
    check(rem(-9223372036854775808, -1) == 0)
    check(-9223372036854775808 * 1 == -9223372036854775808)
    check(9223372036854775807 * 0 == 0)
    check(-2 * -3 == 6)
    check(not (1 == 2) and true)

    if false do
      local = "bad"
      IO.puts(local)
    else
      local = "else"
      IO.puts(local)
    end

    IO.puts("done")
  end

  def forward(x), do: x * 2
end

Language.main()
