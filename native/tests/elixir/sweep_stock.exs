defmodule Inventory do
  use Agent
  def start_link(items), do: Agent.start_link(fn -> items end, name: __MODULE__)
  def stock(item), do: Agent.get(__MODULE__, &Map.get(&1, item, 0))
  def take(item, n) do
    Agent.get_and_update(__MODULE__, fn items ->
      have = Map.get(items, item, 0)
      if have >= n, do: {:ok, Map.put(items, item, have - n)}, else: {:error, items}
    end)
  end
end

defmodule SweepStock do
  def main do
    {:ok, _} = Inventory.start_link(%{"apple" => 5})
    IO.inspect(Inventory.take("apple", 3))
    IO.inspect(Inventory.take("apple", 3))
    IO.inspect(Inventory.stock("apple"))
    IO.inspect(Inventory.stock("pear"))
  end
end

SweepStock.main()
