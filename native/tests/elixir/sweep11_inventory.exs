defmodule Inventory do
  def parse(line) do
    case String.split(line, ",") do
      [name, qty, price] ->
        with {q, ""} <- Integer.parse(qty),
             {p, ""} <- Float.parse(price) do
          {:ok, %{name: name, qty: q, price: p}}
        else
          _ -> {:error, line}
        end
      _ -> {:error, line}
    end
  end
  def total(items), do: Enum.reduce(items, 0.0, fn i, acc -> acc + i.qty * i.price end)
end

defmodule Sweep11Inventory do
  def main do
    lines = ["apple,3,0.5", "pear,x,1.0", "fig,2,2.25", "bad"]
    {good, bad} = lines |> Enum.map(&Inventory.parse/1) |> Enum.split_with(&match?({:ok, _}, &1))
    items = Enum.map(good, fn {:ok, i} -> i end)
    IO.inspect(length(items))
    IO.inspect(Enum.map(bad, fn {:error, l} -> l end))
    IO.puts(Float.round(Inventory.total(items), 2))
  end
end

Sweep11Inventory.main()
