defmodule Twice do
  def same({x, x}), do: :same
  def same({_, _}), do: :different
  def first([h, h | _]) when h > 0, do: :pair
  def first(_), do: :no
end

defmodule TwiceBound do
  def main do
    IO.inspect(Twice.same({1, 1}))
    IO.inspect(Twice.same({1, 2}))
    IO.inspect(Twice.first([3, 3, 4]))
    IO.inspect(Twice.first([3, 4]))
    IO.inspect(Twice.first([-1, -1]))
    case {2, 2} do
      {a, a} -> IO.puts("equal")
      _ -> IO.puts("not")
    end
    case {2, 3} do
      {a, a} -> IO.puts("equal")
      _ -> IO.puts("not")
    end
    IO.inspect(Enum.sum([10, 5.5]))
    IO.inspect([1, 2.5])
    IO.inspect(Enum.max([1, 2.5]))
  end
end

TwiceBound.main()
