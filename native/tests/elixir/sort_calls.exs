defmodule Main do
  def main() do
    IO.inspect(Enum.sort([3, 1, 2, 3, 1], fn a, b ->
      IO.inspect({a, b})
      a <= b
    end))
    s = Stream.map([3, 1, 2, 3], fn n ->
      IO.inspect({:read, n})
      n
    end)
    IO.inspect(Enum.sort(s, fn a, b ->
      IO.inspect({a, b})
      a <= b
    end))
    IO.inspect(Enum.max(4..1//-1, fn a, b ->
      IO.inspect({a, b})
      a >= b
    end))

    IO.inspect(Enum.sort([1, 4, 3, 2, 1, 6, 3, 0, 5], fn a, b ->
      IO.inspect({a, b})
      a <= b
    end))
    IO.inspect(Enum.sort_by([3, 1, 2], fn n -> n end, :desc))
  end
end
Main.main()
