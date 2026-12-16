defmodule Main do
  def items(_n) do
    IO.puts("read")
    %{a: &Integer.to_string/1}
  end

  def key() do
    IO.puts("key")
    :b
  end

  def main() do
    try do
      _ = Map.fetch!(items(4), key())
    rescue
      outer in KeyError ->
        try do
          _ = Map.fetch!(items(5), :c)
        rescue
          inner in KeyError -> IO.inspect(inner.key)
        end
        IO.inspect(outer.key)
        f = Map.fetch!(outer.term, :a)
        IO.puts(f.(7))
    end
  end
end

Main.main()
