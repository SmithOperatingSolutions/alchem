defmodule Shop.Item do
  defstruct name: "", price: 0

  def new(name, price), do: %Shop.Item{name: name, price: price}
end

defmodule Shop.Cart do
  def total(items), do: Enum.reduce(items, 0, fn item, sum -> sum + item.price end)
end

defmodule Shop.Tax.Rate do
  def apply(amount), do: div(amount * 120, 100)
end

defmodule Main do
  alias Shop.{Item, Cart}
  alias Shop.Tax.{Rate}

  def main do
    items = [Item.new("tea", 300), Item.new("cup", 950)]
    IO.inspect(Cart.total(items))
    IO.inspect(Rate.apply(Cart.total(items)))
    IO.inspect(Enum.map(items, fn %Item{name: name} -> name end))
  end
end

Main.main()
