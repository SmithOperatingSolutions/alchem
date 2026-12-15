# Map.fetch of a record (a map of atom keys whose values are of several
# types): {:ok, value}, as Elixir's, printed, matched and compared.
defmodule Main do
  def main() do
    r = %{a: 1, b: "x"}
    IO.inspect(Map.fetch(r, :a))
    case Map.fetch(r, :b) do
      {:ok, v} -> IO.inspect(v)
      :error -> IO.puts("none")
    end
    x = Map.fetch(r, :a)
    IO.inspect(x)
    {:ok, y} = Map.fetch(r, :b)
    IO.inspect(y)
    IO.inspect(Map.fetch(r, :a) == {:ok, 1})
    with {:ok, z} <- Map.fetch(r, :a), do: IO.inspect(z + 1)
  end
end

Main.main()
