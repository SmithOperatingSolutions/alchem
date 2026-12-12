# A program's own exception, and Elixir's it names, rescued by a bare arm
# and given out of it: the exception, as Elixir's.
defmodule Bad do
  defexception message: "bad thing"
end

defmodule Main do
  def risky(n) do
    if n == 1, do: raise(Bad)
    if n == 2, do: raise(Bad, "worse")
    if n == 3, do: raise("plain")
    if n == 4, do: raise(ArgumentError, "arg")
    n
  end

  def tried(n) do
    try do
      {:ok, risky(n)}
    rescue
      e -> {:error, e}
    end
  end

  def main() do
    z = try do raise Bad rescue e -> e end
    IO.inspect(z)
    IO.inspect(z.__struct__)
    IO.puts(Exception.message(z))
    IO.puts(z.message)
    Enum.each(0..4, fn n -> IO.inspect(tried(n)) end)
  end
end

Main.main()
