defmodule Main do
  import Bitwise

  @spec big(integer()) :: BigInt.t()
  def big(n), do: n

  def main do
    a = (big(1) <<< 121) + 5
    b = (big(1) <<< 60) - 1
    IO.inspect({~~~(a ||| b), ~~~(~~~a), band(a, b), bsr(a, 60)})
    IO.inspect({a &&& b, a ||| b, a ^^^ b, ~~~a})
    IO.inspect({-a &&& -b, -a ||| -b, Bitwise.bxor(-a, -b)})
    IO.inspect({Bitwise.band(-a, 15), Bitwise.bor(3, -a), Bitwise.bnot(-a)})
    IO.inspect({-a >>> 60, a <<< -60, a >>> -3})
    IO.inspect({a &&& 0, -1 ||| a, a ^^^ -1, ~~~big(-1)})
    IO.inspect({Bitwise.bsl(a, 0), Bitwise.bsr(-a, 200), a ^^^ a})
  end
end

Main.main()
