defmodule Main do
  import Bitwise

  @spec big(integer()) :: BigInt.t()
  def big(n), do: n

  def main do
    a = big(1) <<< 90
    IO.inspect({~~~~~~a, ~~~ ~~~a, ~~~(~~~a)})
    IO.inspect({-~~~a, ~~~-a, ~~~~~~(a + 1), ~~~~~~~~~a})
    IO.inspect({~~~~~~big(42), ~~~~~~a + 1, -(-a)})
    IO.inspect({~~~~~~42, ~~~(~~~42), -(-42)})
  end
end

Main.main()
