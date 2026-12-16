defmodule Prices do
  def price(items, k), do: Map.fetch!(items, k)
end

defmodule Store do
  def get(items, k), do: Map.fetch!(items, k)
end

defmodule Main do

  def main() do
    IO.inspect(Prices.price(%{tea: 2}, :tea))
    try do
      IO.inspect(Store.get(%{qty: 4}, :price))
    rescue
      e in KeyError -> IO.inspect({e.key, e.term})
    end
  end
end

Main.main()
