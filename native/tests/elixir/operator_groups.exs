defmodule Main do
  import Bitwise

  def main do
    a = 42
    IO.inspect({-(-a), ~~~(~~~a), -(~~~a), ~~~(-a), ~~~(-1)})
    IO.inspect({not (not true), !(!false), !(not true)})
    IO.inspect({(2 ** 3) ** 2, 2 ** (3 ** 2)})
    IO.inspect({10 - (6 - 3), (10 - 6) - 3, (a == 42) == true})
    IO.inspect(Enum.map(1..(a - 38)//2, &(-(-&1))))
    IO.inspect(([1, 2, 3] -- [1]) -- [2])
    IO.inspect([1, 2, 3] -- ([1] -- [2]))
    power = (2 ** 3) **
      2
    remainder = ([1, 2, 3] -- [1]) --
      [2]
    both = true && false and
      true
    IO.inspect({power, remainder, both})
  end
end

Main.main()
