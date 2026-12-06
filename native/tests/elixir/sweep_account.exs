defmodule Account do
  defstruct balance: 0, history: []
  def deposit(%Account{} = a, amount) when amount > 0 do
    {:ok, %Account{a | balance: a.balance + amount, history: [{:deposit, amount} | a.history]}}
  end
  def deposit(_, _), do: {:error, :invalid_amount}
  def withdraw(%Account{balance: b} = a, amount) when amount <= b do
    {:ok, %Account{a | balance: b - amount, history: [{:withdraw, amount} | a.history]}}
  end
  def withdraw(_, _), do: {:error, :insufficient_funds}
end
defmodule SweepAccount do
  def main do
    with {:ok, a} <- Account.deposit(%Account{}, 100),
         {:ok, a} <- Account.withdraw(a, 30),
         {:ok, a} <- Account.withdraw(a, 500) do
      IO.inspect(a.balance)
    else
      {:error, reason} -> IO.puts("failed: #{reason}")
    end
    {:ok, a} = Account.deposit(%Account{}, 50)
    IO.inspect(a.balance)
    IO.inspect(Enum.reverse(a.history))
    IO.inspect(Account.deposit(a, -5))
  end
end

SweepAccount.main()
