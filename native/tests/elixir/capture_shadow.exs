defmodule Main do
  def main() do
    c1__ = "s"
    c_1__ = 1
    IO.inspect(Enum.map([%{x: 1}], &(&1.x + byte_size(c1__))))
    IO.inspect(Enum.map([%{x: 2}], &(&1.x + c_1__)))
  end
end
Main.main()
