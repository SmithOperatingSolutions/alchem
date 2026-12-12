# What a bare rescue arm's name holds once it leaves the arm: the
# exception, of the kind the failure is of, as Elixir's.
defmodule Main do
  def parsed(text) do
    try do
      {:ok, String.to_integer(text)}
    rescue
      e -> {:error, e}
    end
  end

  def divided(a, b) do
    try do
      {:ok, div(a, b)}
    rescue
      e -> {:error, e}
    end
  end

  def main() do
    x = try do String.to_integer("zz"); raise "not reached" rescue e -> e end
    IO.inspect(x)
    IO.puts(Exception.message(x))
    y = try do raise ArgumentError, "no" rescue e -> e end
    IO.inspect(y)
    IO.inspect(y.__struct__)
    IO.puts(y.message)
    IO.inspect(parsed("12"))
    IO.inspect(parsed("1x"))
    m = try do Enum.max(Enum.filter([1, 2], fn n -> n > 5 end)); raise "not reached" rescue e -> e end
    IO.inspect(m)
    IO.inspect(m.__struct__)
    IO.inspect(divided(7, 0))
    IO.puts(inspect(try do raise "boom" rescue e -> e end))
    IO.inspect([try do raise "a" rescue e -> e end, try do raise ArgumentError, "b" rescue e -> e end])
  end
end

Main.main()
