defmodule Bank.Account do
  defstruct id: nil, owner: "", balance: 0
  def open(id, owner), do: %__MODULE__{id: id, owner: owner}
end
defmodule Bank do
  alias Bank.Account
  def transfer(from, to, amount) when amount > 0 do
    cond do
      from.balance < amount -> {:error, :insufficient}
      true -> {:ok, %Account{from | balance: from.balance - amount}, %Account{to | balance: to.balance + amount}}
    end
  end
end

defmodule SweepBank do
  def main do
    a = %{Bank.Account.open(1, "ann") | balance: 100}
    b = Bank.Account.open(2, "bob")
    {:ok, a2, b2} = Bank.transfer(a, b, 40)
    IO.inspect({a2.balance, b2.balance})
    IO.inspect(Bank.transfer(b, a, 5))
  end
end

SweepBank.main()
