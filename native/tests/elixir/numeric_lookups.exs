defmodule Main do
  def marked(label, value) do
    IO.puts(label)
    value
  end

  def main() do
    numbers = [1.0, 2.0]
    IO.inspect(Enum.member?(Enum.reverse(numbers), 1))
    walked = Stream.map(numbers, fn x -> IO.inspect(x) end)
    IO.inspect(Enum.member?(walked, 1))
    IO.inspect(List.delete(Enum.reverse(numbers), 1))
    IO.inspect(MapSet.member?(MapSet.new(numbers), 1))
    IO.inspect(Map.get(%{1 => :a}, 1.0))
    IO.inspect(Map.has_key?(%{1 => :a}, 1.0))
    IO.inspect(Map.delete(%{1 => :a}, 1.0))
    IO.inspect(Map.get(marked("map", %{1 => :a}), marked("key", 1.0), marked("default", :b)))
  end
end

Main.main()
