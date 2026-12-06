defmodule Money do
  defstruct amount: 0, currency: :usd
  def new(amount, currency \\ :usd), do: %Money{amount: amount, currency: currency}
  def add(%Money{currency: c} = a, %Money{currency: c} = b), do: {:ok, %Money{a | amount: a.amount + b.amount}}
  def add(_, _), do: {:error, :currency_mismatch}
  def to_string(%Money{amount: a, currency: c}), do: "#{div(a, 100)}.#{String.pad_leading(Integer.to_string(rem(a, 100)), 2, "0")} #{c}"
end

defmodule SweepMoney do
  def main do
    {:ok, m} = Money.add(Money.new(150), Money.new(275))
    IO.puts(Money.to_string(m))
    IO.inspect(Money.add(Money.new(1), Money.new(1, :eur)))
  end
end

SweepMoney.main()
