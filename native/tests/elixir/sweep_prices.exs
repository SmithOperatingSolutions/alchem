defmodule Prices do
  @tax 0.2
  def with_tax(price), do: Float.round(price * (1 + @tax), 2)
  def discount(price, pct) when pct in 0..100, do: price - price * pct / 100
  def summary(items) do
    total = items |> Enum.map(fn {_, p} -> p end) |> Enum.sum()
    %{count: length(items), total: total, with_tax: with_tax(total)}
  end
end

defmodule SweepPrices do
  def main do
    IO.inspect(Prices.with_tax(10.0))
    IO.inspect(Prices.discount(80, 25))
    s = Prices.summary([{"a", 10}, {"b", 5.5}])
    IO.inspect(s.count)
    IO.inspect(s.total)
    IO.inspect(s.with_tax)
  end
end

SweepPrices.main()
