# An if or a case bound to a name whose first way out is :error and whose
# other is a fetch's {:ok, value} or :error.
defmodule Main do
  def main() do
    m = %{a: 1}
    r = if map_size(m) > 5 do :error else Map.fetch(m, :a) end
    IO.inspect(r)
    s = case map_size(m) do
      1 -> :error
      _ -> Map.fetch(m, :a)
    end
    IO.inspect(s)
    t = case map_size(m) do
      7 -> :error
      _ -> Map.fetch(m, Enum.at([:b], 0))
    end
    IO.inspect(t)
    x = if map_size(m) > 3, do: :error, else: Map.fetch(%{a: 2}, :a)
    IO.inspect(x)
    y = if map_size(m) == 1 do :error else Base.decode64("YWI=") end
    IO.inspect(y)
    case x do
      {:ok, v} -> IO.puts("got #{v}")
      :error -> IO.puts("none")
    end
  end
end

Main.main()
