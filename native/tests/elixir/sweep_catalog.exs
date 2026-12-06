defmodule Catalog do
  defstruct items: %{}
  def add(%Catalog{items: items} = c, sku, name, price) do
    %Catalog{c | items: Map.put(items, sku, %{name: name, price: price})}
  end
  def price(%Catalog{items: items}, sku) do
    case Map.get(items, sku) do
      nil -> {:error, :unknown_sku}
      %{price: p} -> {:ok, p}
    end
  end
  def cheapest(%Catalog{items: items}), do: items |> Map.values() |> Enum.min_by(& &1.price) |> Map.get(:name)
end
defmodule SweepCatalog do
  def main do
    c = %Catalog{} |> Catalog.add("a1", "pen", 300) |> Catalog.add("b2", "ink", 150)
    IO.inspect(Catalog.price(c, "a1"))
    IO.inspect(Catalog.price(c, "zz"))
    IO.puts(Catalog.cheapest(c))
  end
end

SweepCatalog.main()
