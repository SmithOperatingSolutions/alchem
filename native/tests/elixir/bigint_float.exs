defmodule Main do
  @spec big(integer()) :: BigInt.t()
  def big(n), do: n

  @spec wide(float()) :: BigInt.t()
  def wide(x), do: trunc(x)

  def main do
    a = big(2) ** 80
    half = big(2) ** 27
    IO.inspect(:erlang.float(a + half))
    IO.inspect(:erlang.float(a + half + 1))
    IO.inspect(:erlang.float(-a - 3 * half))
    IO.inspect(:erlang.float(big(2) ** 1024 - big(2) ** 971))
    IO.inspect(wide(-3.75))
    IO.inspect(wide(0.25))
    IO.inspect(wide(-1.5e100))
    IO.inspect(wide(:erlang.float(a)))
  end
end

Main.main()
