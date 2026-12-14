# Enum.fetch! of a list past its end fails as Elixir's Enum.OutOfBoundsError
# does: the position asked for and the list, as inspect writes it.
defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
  end

  def main() do
    show(fn -> inspect(Enum.fetch!([1, 2], 5)) end)
    show(fn -> inspect(Enum.fetch!([true], -3)) end)
    show(fn -> inspect(Enum.fetch!([[0], [1000]], 9223372036854775807)) end)
    show(fn -> inspect(Enum.fetch!(["a\"b", "x"], 2)) end)
    show(fn -> inspect(Enum.fetch!([%{"a" => [1]}, %{"b" => []}], 4)) end)
    show(fn -> inspect(Enum.fetch!(Enum.to_list(1..60), 70)) end)
    show(fn -> inspect(Enum.fetch!([:a, :b], 1)) end)
  end
end

Main.main()
