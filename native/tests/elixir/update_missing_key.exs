# Map.update! of a key the map has not: Elixir's KeyError, of the key and
# the map, once every argument is evaluated; the function is never called.
# A map of several keys is shown by its message's first line and its
# fields, as Elixir prints such a map's keys in an order of its own.
defmodule Main do
  def first_line(text), do: hd(String.split(text, "\n"))

  def main() do
    record = %{a: 1, b: "s"}
    try do
      Map.update!(record, :missing, fn v -> v end)
    rescue
      e -> IO.puts(first_line(Exception.message(e)))
    end
    try do
      Map.update!(send(self(), :m) && record, :c, fn v -> v + 1 end)
    rescue
      e in KeyError -> IO.puts(first_line(Exception.message(e)))
    end
    receive do
      m -> IO.inspect(m)
    end
    try do
      Map.update!(record, :d, &String.upcase/1)
    rescue
      e in KeyError -> IO.inspect(first_line(Exception.message(e)))
    end
    point = %{x: 1.5, y: 2.5}
    try do
      Map.update!(point, :z, fn v -> v * 2 end)
    rescue
      e in KeyError -> IO.puts(first_line(Exception.message(e)))
    end
    counts = %{a: 1}
    try do
      Map.update!(counts, :z, fn v -> v + 1 end)
    rescue
      e in KeyError -> IO.puts(Exception.message(e))
    end
    updated = Map.update!(record, :a, fn v -> v + 1 end)
    IO.inspect({updated.a, updated.b})
    moved = Map.update!(point, :x, fn v -> v * 2 end)
    IO.inspect({moved.x, moved.y})
  end
end
Main.main()
