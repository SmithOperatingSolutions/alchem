defmodule Prices do
  def price(items, k), do: Map.fetch!(items, k)
end

defmodule Store do
  def get(items, k), do: Map.fetch!(items, k)
end

defmodule Main do

  def main() do
    try do
      IO.inspect(Prices.price(%{"tea" => 2}, "milk"))
    rescue
      e in KeyError -> IO.inspect({e.key, e.term})
    end
    try do
      IO.inspect(Store.get(%{qty: 4}, :price))
    rescue
      e in KeyError -> IO.inspect({e.key, e.term})
    end
  end
end

Main.main()
