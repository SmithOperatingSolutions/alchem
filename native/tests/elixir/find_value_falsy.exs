defmodule FindValueFalsy do
  # Enum.find_value gives the first truthy value its function gives, or nil
  # (or the default): false is falsy, so a function that gives false or
  # nil, an if without an else, finds nothing; true is the value found.
  # Of a list and of a map.
  def main() do
    IO.inspect(Enum.find_value([1, 2], fn x -> if x > 1, do: false end))
    IO.inspect(Enum.find_value([1, 2], fn x -> if x > 1, do: x == 1 end))
    IO.inspect(Enum.find_value([1, 2], fn x -> if x > 1, do: x == 2 end))
    IO.inspect(Enum.find_value([], fn x -> if x > 1, do: true end))
    IO.inspect(Enum.find_value([1, 2], false, fn x -> if x > 1, do: false end))
    IO.inspect(Enum.find_value([1, 2], true, fn x -> if x > 5, do: false end))
    IO.inspect(Enum.find_value([3, 1], false, fn x -> if x > 2, do: true end))
    m = %{a: false, b: true}
    IO.inspect(Enum.find_value([:a, :c], fn k -> Map.get(m, k) end))
    IO.inspect(Enum.find_value([:a, :b], fn k -> Map.get(m, k) end))
    IO.inspect(Enum.find_value(%{1 => 2}, fn {k, _} -> if k > 0, do: false end))
    IO.inspect(Enum.find_value(%{1 => 2, 3 => 4}, fn {k, _} -> if k > 2, do: true end))
    IO.inspect(Enum.find_value(%{1 => 2}, true, fn {k, _} -> if k > 0, do: false end))
    seen = Enum.find_value([1, 2, 3], fn x ->
      IO.puts("at #{x}")
      if x > 1, do: x == 2
    end)
    IO.inspect(seen)
  end
end

FindValueFalsy.main()
