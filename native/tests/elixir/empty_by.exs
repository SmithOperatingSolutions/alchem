defmodule Main do
  def fallback() do
    IO.puts("empty")
    0
  end

  def main() do
    IO.inspect(Enum.min_by([], &abs/1, fn -> 0 end))
    IO.inspect(Enum.max_by([], &abs/1, &fallback/0))
    IO.inspect(Enum.min_by([3, -1, 1], &abs/1, &fallback/0))
    IO.inspect(Enum.max_by([-4, 4, 3], &abs/1, &fallback/0))
    empty = Stream.filter([1, 2], fn x -> x > 2 end)
    IO.inspect(Enum.min_by(empty, &abs/1, &fallback/0))
    IO.inspect(Enum.max_by(empty, &abs/1, fn -> 42 end))
    items = Stream.map([1, 4, -4], fn x -> IO.inspect(x) end)
    IO.inspect(Enum.max_by(items, &abs/1, &fallback/0))
  end
end

Main.main()
