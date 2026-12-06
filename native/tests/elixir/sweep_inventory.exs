defmodule Inventory do
  def new, do: %{}
  def add(inv, item, qty), do: Map.update(inv, item, qty, &(&1 + qty))
  def remove(inv, item, qty) do
    case Map.fetch(inv, item) do
      {:ok, have} when have >= qty -> {:ok, Map.put(inv, item, have - qty)}
      {:ok, _} -> {:error, :insufficient}
      :error -> {:error, :not_found}
    end
  end
  def total(inv), do: inv |> Map.values() |> Enum.sum()
end

defmodule SweepInventory do
  def main do
    inv = Inventory.new() |> Inventory.add("apple", 3) |> Inventory.add("pear", 2) |> Inventory.add("apple", 1)
    IO.inspect(Inventory.total(inv))
    case Inventory.remove(inv, "apple", 2) do
      {:ok, left} -> IO.inspect(Enum.sort(Map.to_list(left)))
      {:error, why} -> IO.puts("no: #{why}")
    end
    IO.inspect(Inventory.remove(inv, "kiwi", 1))
    IO.inspect(Inventory.remove(inv, "pear", 9))
  end
end

SweepInventory.main()
