defmodule Cart do
  def total(items) do
    items
    |> Enum.map(fn %{price: p, qty: q} -> p * q end)
    |> Enum.sum()
  end
  def apply_discount(total, code) do
    case code do
      "TEN" -> total * 0.9
      "HALF" -> total / 2
      _ -> total
    end
  end
end

defmodule Sweep13Cart do
  def main do
    items = [%{price: 10, qty: 2}, %{price: 5, qty: 3}]
    t = Cart.total(items)
    IO.inspect(t)
    IO.inspect(Cart.apply_discount(t, "TEN"))
    IO.inspect(Cart.apply_discount(t, "NONE"))
  end
end

Sweep13Cart.main()
