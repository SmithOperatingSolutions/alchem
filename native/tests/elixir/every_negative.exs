# take_every, drop_every and map_every of a negative nth fail as Elixir's
# FunctionClauseError does, naming the function.
defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
  end

  def main() do
    show(fn -> inspect(Enum.take_every([1, 2, 3], -1)) end)
    show(fn -> inspect(Enum.drop_every([1, 2, 3], -7)) end)
    show(fn -> inspect(Enum.map_every([1, 2, 3], -2, fn x -> x * 10 end)) end)
    show(fn -> inspect(Enum.drop_every(%{a: 1}, -1)) end)
    show(fn -> inspect(Enum.to_list(Stream.take_every([1, 2], -1))) end)
    show(fn -> inspect(Enum.to_list(Stream.drop_every([1, 2], -3))) end)
    show(fn -> inspect(Enum.to_list(Stream.map_every([1, 2], -1, fn x -> x + 1 end))) end)
    show(fn -> inspect(Enum.drop_every([1, 2, 3, 4], 2)) end)
  end
end

Main.main()
