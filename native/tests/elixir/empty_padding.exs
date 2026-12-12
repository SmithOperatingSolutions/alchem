# Padding with the empty text has no clause in Elixir's String.pad_leading
# and pad_trailing, whatever the count; a name IO.ANSI.format has no
# sequence for is a bad argument, whether the sequences are written or not.
defmodule Main do
  def main() do
    IO.puts(String.pad_leading("a", 3, "xy"))

    try do
      String.pad_leading("a", 3, "")
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      String.pad_trailing("ab", 1, "")
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    by = Enum.at(["", "-"], 0)

    try do
      String.pad_trailing("a", 4, by)
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    IO.puts(String.pad_trailing("a", 4, Enum.at(["", "-"], 1)))

    try do
      IO.ANSI.format([:x_y, "a"], true)
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.ANSI.format([:bright, :x_y, "a"], false)
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
  end
end
Main.main()
