# A rescue arm of a list of exceptions, one or several, binds the
# exception the failure is of, as Elixir's does.
defmodule Main do
  def main() do
    try do
      String.to_integer("zz")
    rescue
      e in [ArgumentError] -> IO.puts(e.message)
    end

    try do
      String.to_integer("zz")
    rescue
      e in [ArgumentError, KeyError] -> IO.puts(Exception.message(e))
    end

    try do
      Map.fetch!(Map.new([{:a, 1}]), :b)
    rescue
      e in [ArgumentError, KeyError] -> IO.inspect(e.__struct__)
    end

    try do
      div(1, String.length(""))
    rescue
      e in [ArithmeticError] -> IO.inspect(e)
    end

    try do
      raise "x"
    rescue
      [RuntimeError] -> IO.puts("caught")
    end

    r =
      try do
        String.to_integer("zz")
        "fine"
      rescue
        e in [ArgumentError] -> "failed: " <> e.message
      end

    IO.puts(r)
  end
end

Main.main()
