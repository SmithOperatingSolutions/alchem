defmodule Store do
  def get(items, k), do: Map.fetch!(items, k)
end

defmodule Main do

  def main() do
    try do
      IO.inspect(Store.get(%{qty: 4}, :price))
    rescue
      e in KeyError -> IO.inspect({e.key, e.term})
    end
  end
end

Main.main()
