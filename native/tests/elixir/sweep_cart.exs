defmodule Cart do
  defstruct items: [], discount: 0
  def add(cart, name, price, qty \\ 1), do: %Cart{cart | items: [{name, price, qty} | cart.items]}
  def subtotal(%Cart{items: items}), do: Enum.reduce(items, 0, fn {_, p, q}, acc -> acc + p * q end)
  def total(%Cart{discount: d} = cart), do: subtotal(cart) * (100 - d) / 100
  def names(cart), do: cart.items |> Enum.map(&elem(&1, 0)) |> Enum.reverse()
end
defmodule SweepCart do
  def main do
    cart = %Cart{} |> Cart.add("pen", 3) |> Cart.add("book", 12, 2)
    IO.inspect(Cart.subtotal(cart))
    IO.inspect(Cart.total(%Cart{cart | discount: 10}))
    IO.inspect(Cart.names(cart))
  end
end

SweepCart.main()
