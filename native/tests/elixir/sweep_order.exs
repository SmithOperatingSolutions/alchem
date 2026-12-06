defmodule Order do
  defstruct id: 0, lines: [], status: :new
  def add_line(order, sku, qty), do: %{order | lines: order.lines ++ [{sku, qty}]}
  def submit(%Order{lines: []}), do: {:error, :empty}
  def submit(%Order{} = o), do: {:ok, %{o | status: :submitted}}
  def total_qty(%Order{lines: lines}), do: lines |> Enum.map(&elem(&1, 1)) |> Enum.sum()
end

defmodule SweepOrder do
  def main do
    o = %Order{id: 1} |> Order.add_line("a", 2) |> Order.add_line("b", 3)
    IO.inspect(Order.total_qty(o))
    {:ok, s} = Order.submit(o)
    IO.inspect(s.status)
    IO.inspect(Order.submit(%Order{id: 2}))
  end
end

SweepOrder.main()
