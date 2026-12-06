defmodule Shop do
  def price(item) do
    prices = %{apple: 50, pear: 75, plum: 20}
    Map.get(prices, item, 0)
  end
  def bill(basket) do
    lines = for {item, qty} <- basket, do: {item, qty, price(item) * qty}
    total = lines |> Enum.map(fn {_, _, cost} -> cost end) |> Enum.sum()
    {lines, total}
  end
  def format(cents), do: "$#{div(cents, 100)}.#{String.pad_leading(Integer.to_string(rem(cents, 100)), 2, "0")}"
end

defmodule SweepShop do
  def main do
    {lines, total} = Shop.bill(apple: 3, plum: 2, kiwi: 1)
    for {item, qty, cost} <- lines, do: IO.puts("#{qty} x #{item} = #{Shop.format(cost)}")
    IO.puts("total #{Shop.format(total)}")
  end
end

SweepShop.main()
