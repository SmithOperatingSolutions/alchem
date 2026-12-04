defmodule ExceptionsRescued do
  def check(n) do
    if n < 0, do: raise(ArgumentError, "negative")
    String.to_integer(if n == 0, do: "zero", else: "7")
  end

  def tried(n) do
    try do
      check(n)
    rescue
      e in ArgumentError ->
        IO.puts("argument: " <> String.slice(e.message, 0, 8))
        -1
      e in ArithmeticError -> -2
    end
  end

  def main() do
    r = try do
      raise "boom"
    rescue
      e -> e
    end
    IO.inspect(r)
    IO.puts(r.message)
    try do
      raise "one"
    rescue
      e ->
        IO.inspect(e)
        IO.puts(Exception.message(e))
        IO.puts(e.message)
    end
    try do
      raise "two"
    rescue
      e -> IO.puts("got " <> e.message)
    end
    try do
      IO.inspect(1 / 0)
    rescue
      e -> IO.inspect(e)
    end
    IO.inspect(Enum.map([-1, 0, 5], fn n -> tried(n) end))
    try do
      if length([1]) == 1, do: raise(ArgumentError, "mine")
    rescue
      ArgumentError -> IO.puts("an argument error")
    end
  end
end

ExceptionsRescued.main()
