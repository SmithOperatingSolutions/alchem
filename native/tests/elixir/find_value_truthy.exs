# Enum.find_value with a function that gives a boolean: the first truthy
# value (true), or nil / the default where every one is false.
defmodule Main do
  def main() do
    IO.inspect(Enum.find_value([""], true, fn _ -> false end))
    IO.inspect(Enum.find_value([1, 2], fn x -> x > 1 end))
    IO.inspect(Enum.find_value([1, 2], fn x -> x > 5 end))
    IO.inspect(Enum.find_value([1, 2], false, fn x -> x > 5 end))
    IO.inspect(Enum.find_value([], true, fn x -> x > 5 end))
    IO.inspect(Enum.find_value(["a", "bb"], fn s -> String.length(s) == 2 end))
    IO.inspect(Enum.find_value([1, 2, 3], fn x -> if x > 1, do: x * 10 end))
    n = Enum.find_value([3, 4], 0, fn x -> if rem(x, 2) == 0, do: x end)
    IO.inspect(n)
  end
end

Main.main()
