# Enum.fetch! past the end of what it is given fails as Elixir's
# Enum.OutOfBoundsError does, naming the position and what was traversed
# as inspect writes it: an empty list, a list of a generic function, a map,
# a range (stepped, negative positions too) and a set.
defmodule Shapes do
  def at(items, i) do
    Enum.fetch!(items, i)
  end

  def last_of(items, i), do: Enum.fetch!(items, i)
end

defmodule Main do
  def main() do
    try do
      IO.inspect(Enum.fetch!([], 0))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Enum.fetch!([1, 2], 2))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Shapes.at([:a, :b], 5))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Shapes.at(["x"], -2))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Shapes.at([[1], [2, 3]], 1))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Shapes.last_of([1.5], 3))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Enum.fetch!(%{a: 1}, 3))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Enum.fetch!(%{"k" => [1]}, -2))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Enum.fetch!(%{"a" => 1, "b" => 2}, 1))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Enum.fetch!(1..3, 7))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Enum.fetch!(1..3, -4))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Enum.fetch!(1..3, -1))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Enum.fetch!(1..10//3, 9))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Enum.fetch!(10..1//-3, 2))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Enum.fetch!(10..1//-3, 4))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Enum.fetch!(MapSet.new([1]), 2))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Enum.fetch!(MapSet.new(["a", "b"]), 1))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
    try do
      IO.inspect(Enum.fetch!(Enum.to_list(1..3) |> Enum.map(&(&1 * 2)), 3))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
  end
end
Main.main()
