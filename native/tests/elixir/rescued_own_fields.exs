# A program's own exception with fields besides its message, given out of
# a bare rescue arm: the exception with each field as it was raised.
defmodule Bad do
  defexception [:code, :where, message: "bad thing"]
end

defmodule Main do
  def risky(n) do
    if n == 1, do: raise(Bad, code: 7)
    if n == 2, do: raise(Bad, code: 8, where: "there", message: "worse")
    if n == 3, do: raise(Bad)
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
    Enum.each(0..4, fn n -> IO.inspect(tried(n)) end)
    IO.puts(inspect([tried(1), tried(2)]))
    case tried(2) do
      {:error, e} -> IO.puts(Exception.message(e))
      {:ok, _} -> IO.puts("none")
    end
  end
end

Main.main()
