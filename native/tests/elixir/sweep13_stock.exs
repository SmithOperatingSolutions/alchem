defmodule Inventory2 do
  def restock(stock, item, n) do
    Map.update(stock, item, n, fn old -> old + n end)
  end
  def take(stock, item, n) do
    case Map.fetch(stock, item) do
      {:ok, have} when have >= n -> {:ok, Map.put(stock, item, have - n)}
      {:ok, _} -> {:error, :not_enough}
      :error -> {:error, :unknown}
    end
  end
end

defmodule Sweep13Stock do
  def main do
    s = %{"apple" => 3}
    s = Inventory2.restock(s, "pear", 2)
    IO.inspect(Inventory2.take(s, "apple", 2))
    IO.inspect(Inventory2.take(s, "apple", 5))
    IO.inspect(Inventory2.take(s, "kiwi", 1))
  end
end

Sweep13Stock.main()
