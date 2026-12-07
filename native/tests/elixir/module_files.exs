defmodule Shop do
  defmodule Item do
    defstruct name: "", price: 0

    def label(i), do: i.name <> " " <> Integer.to_string(i.price)
  end

  def total(items), do: Enum.sum(Enum.map(items, fn i -> i.price end))
end

defmodule Left do
  def side(), do: "left"
end

defmodule Right do
  def side(), do: "right"
end

defmodule Main do

  def describe(%Shop.Item{name: n}), do: "item " <> n

  def main() do
    tea = %Shop.Item{name: "tea", price: 3}
    cup = %Shop.Item{name: "cup", price: 5}
    IO.puts(Shop.Item.label(tea))
    IO.puts(Shop.total([tea, cup]))
    IO.puts(describe(cup))
    IO.inspect(tea)
    IO.puts(Left.side() <> " " <> Right.side())
  end
end

Main.main()
