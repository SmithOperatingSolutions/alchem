defmodule InspectLayout do
  def main do
    IO.inspect(Enum.to_list(1..40))
    IO.inspect(Enum.map(1..12, fn i -> {i, "item #{i}"} end))
    Enum.map(1..5, fn i -> {i, "item #{i} padded out to be long"} end) |> IO.inspect(label: "items")
    IO.inspect({:ok, Enum.to_list(100..130)})
    IO.inspect(%{"key one" => [1, 2], "key two" => Enum.to_list(1..30)})
    IO.inspect([a: Enum.to_list(1..10), b: Enum.to_list(20..45)])
    IO.inspect(Enum.map(1..30, fn i -> i * 1000 end))
    IO.inspect([String.duplicate("y", 50), String.duplicate("z", 50)])
    IO.inspect(Enum.to_list(1..250))
    IO.puts(inspect(Enum.to_list(1..30)))
  end
end

InspectLayout.main()
