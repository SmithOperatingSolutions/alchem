defmodule Higher do
  def twice(f, x), do: f.(f.(x))
  def run(f, n), do: Enum.map(1..n, fn i -> f.(i) end)
  def apply_all(fs, x), do: Enum.map(fs, fn f -> f.(x) end)
  def withdraw(b, n), do: if b >= n, do: :ok, else: {:error, :funds}
  def larger(a, b), do: if a > b, do: a, else: b
end
defmodule Retry do
  def run(f, attempts) do
    Enum.reduce_while(1..attempts, {:error, :none}, fn i, _ ->
      case f.(i) do
        {:ok, v} -> {:halt, {:ok, v}}
        {:error, e} -> {:cont, {:error, e}}
      end
    end)
  end
end
defmodule HigherFns do
  def main do
    IO.inspect(Higher.twice(fn y -> y * 2 end, 3))
    IO.inspect(Higher.run(fn i -> i * i end, 3))
    IO.inspect(Higher.apply_all([fn y -> y + 1 end, fn y -> y * 10 end], 3))
    IO.inspect(Higher.withdraw(10, 5))
    IO.inspect(Higher.withdraw(1, 5))
    IO.inspect(Higher.larger(3, 9))
    IO.inspect(Retry.run(fn i -> if i >= 3, do: {:ok, i * 10}, else: {:error, :later} end, 5))
    IO.inspect(Retry.run(fn _ -> {:error, :never} end, 2))
    IO.inspect(Enum.find_value(1..5, fn i -> if i > 2, do: i * 10 end))
    IO.inspect(Enum.find_value([1], fn i -> if i > 2, do: i end))
    IO.inspect(Enum.map([1, 2], fn x -> if x > 1, do: x, else: nil end))
    IO.inspect([1, 2] |> length() |> Kernel.+(3))
    IO.inspect("a" |> Kernel.<>("b"))
    IO.inspect([] |> Kernel.==([]))
  end
end

HigherFns.main()
