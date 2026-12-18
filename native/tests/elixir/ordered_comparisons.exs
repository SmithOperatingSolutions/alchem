defmodule Main do
  def main() do
    IO.inspect(Enum.sort(%{3 => 1, 1 => 2, 2 => 0}, fn a, b -> a >= b end))
    IO.inspect({1, 2} < {1, 3})
    IO.inspect([1, 2] <= [1, 3])
    IO.inspect({1, [3]} > {1, [1]})
    IO.inspect(false < true)
    IO.inspect([1, 2] >= [1, 2])
    IO.inspect([1, 2] > [1, 2, 3])
    IO.inspect(Enum.min_max([{}]))
    IO.inspect({} <= {})
    IO.inspect([{1, {}}] < [{2, {}}])
  end
end

Main.main()
