defmodule Main do
  def main do
    IO.inspect(List.first([]))
    IO.inspect(length([]))
    IO.inspect(Enum.empty?([]))
    IO.inspect([])
    IO.inspect(Enum.reverse([]))
    IO.inspect(%{})
    IO.inspect(map_size(%{}))
    IO.inspect(Enum.sum([]))
    IO.inspect(Enum.count([]))
  end
end

Main.main()
