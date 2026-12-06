defmodule Wallet do
  defstruct coins: %{}
  def add(%Wallet{coins: c} = w, coin, n \\ 1), do: %{w | coins: Map.update(c, coin, n, &(&1 + n))}
  def value(%Wallet{coins: c}) do
    rates = %{penny: 1, nickel: 5, dime: 10, quarter: 25}
    Enum.reduce(c, 0, fn {coin, n}, acc -> acc + rates[coin] * n end)
  end
end
defmodule Sweep13Wallet do
  def main do
    w = %Wallet{} |> Wallet.add(:dime, 3) |> Wallet.add(:penny) |> Wallet.add(:quarter, 2)
    IO.inspect(Wallet.value(w))
  end
end

Sweep13Wallet.main()
