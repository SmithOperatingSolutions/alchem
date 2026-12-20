# Floats written with an exponent, negative ones and those of a capital E,
# read as Elixir reads them, as written and as alchem fmt writes them back.
defmodule Main do
  def main() do
    IO.inspect(-7.5e-7)
    IO.inspect({1.0, -7.47811771213341e-7})
    IO.inspect([-1.5e-3, -2.0e3, -2.5e+3, -4, -0.5])
    IO.inspect([a: -1.0e-2, b: -1.0e2])
    IO.inspect(- 7.5e7)
    IO.inspect(-1_000.5e-1)
    IO.inspect(3.0 - 1.0e-1)
    IO.inspect(-(2.0e1))
    x = -6.02e23
    IO.inspect(x * -1.0e-23)
    IO.inspect(-(-x))
    a = 42
    IO.inspect(-(-a))
    IO.inspect([1.0E2, -1.5E-3, 2.5E+3, 1_0.0E1])
    IO.inspect({-6.02E23, 1.0E-2 + 1})
  end
end

Main.main()
