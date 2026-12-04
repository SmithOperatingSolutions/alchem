defmodule Main do
  def main do
    IO.inspect([5, :infinity, 250])
    IO.inspect([{:ok, 1}, {:error, "bad"}, :none])
    IO.inspect(length([:a, {:b, 2}]))
    IO.inspect([1, 2, 3])
    IO.inspect(Enum.map([{:add, 1}, :reset, {:add, 5}], fn
      {:add, n} -> n
      :reset -> 0
    end))
  end
end

Main.main()
