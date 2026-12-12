# A base out of range fails with the exception and message Elixir's
# functions give: Integer.digits and undigits have no clause for it, and
# Integer.to_string, Integer.parse and String.to_integer take it for a bad
# argument.
defmodule Main do
  def main() do
    try do
      Integer.digits(5, 1)
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      Integer.digits(5, 0)
    rescue
      e in [FunctionClauseError] -> IO.puts(Exception.message(e))
    end

    try do
      Integer.undigits([1], 1)
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      Integer.to_string(1, 1)
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      Integer.to_string(1, 37)
    rescue
      e in [ArgumentError] -> IO.puts(Exception.message(e))
    end

    try do
      Integer.parse("1", 1)
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      Integer.parse("1", 37)
    rescue
      e in [ArgumentError] -> IO.puts(Exception.message(e))
    end

    try do
      String.to_integer("1", 1)
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      Integer.undigits([1, 5], 2)
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      Integer.undigits([-20])
    rescue
      e in [ArgumentError] -> IO.puts(Exception.message(e))
    end

    try do
      Integer.undigits([1, 36], 36)
    rescue
      e in ArgumentError -> IO.puts(Exception.message(e))
    end

    IO.inspect(Integer.digits(5, 2))
    IO.inspect(Integer.undigits([1, 0, 1], 2))
    IO.puts(Integer.to_string(35, 36))
    IO.inspect(Integer.parse("z", 36))
  end
end

Main.main()
