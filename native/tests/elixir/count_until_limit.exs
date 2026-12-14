# Enum.count_until of a limit below one fails as Elixir's ArgumentError
# does, saying the limit.
defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
  end

  def main() do
    show(fn -> inspect(Enum.count_until([1, 2], -7)) end)
    show(fn -> inspect(Enum.count_until([1, 2], 0)) end)
    show(fn -> inspect(Enum.count_until([1, 2], fn x -> x > 1 end, 0)) end)
    show(fn -> inspect(Enum.count_until(Stream.map([1, 2], fn x -> x end), fn x -> x > 0 end, -1)) end)
    show(fn -> inspect(Enum.count_until(%{a: 1}, -2)) end)
    show(fn -> inspect(Enum.count_until([1, 2, 3], 2)) end)
  end
end

Main.main()
