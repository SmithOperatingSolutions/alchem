defmodule Bank do
  def withdraw(_balance, amount) when amount <= 0, do: {:error, :invalid}
  def withdraw(balance, amount) when amount > balance, do: {:error, :insufficient}
  def withdraw(balance, amount), do: {:ok, balance - amount}
  def run(balance, ops) do
    Enum.reduce_while(ops, {balance, []}, fn amt, {bal, log} ->
      case withdraw(bal, amt) do
        {:ok, nb} -> {:cont, {nb, [amt | log]}}
        {:error, why} -> {:halt, {bal, [why | log]}}
      end
    end)
  end
end
defmodule MixedPlain do
  def main do
    IO.inspect(Bank.run(100, [10, 20, 200, 5]))
    IO.inspect(Bank.run(100, [10, -1]))
    x = 2
    r = if x == 2, do: :two, else: x
    IO.inspect(r)
    IO.inspect(Enum.map([1, 2, 3], fn x -> if x == 2, do: :two, else: x end))
    IO.inspect(Enum.reduce([1, 2, 3], [], fn x, acc -> if x == 2, do: [:two | acc], else: [x | acc] end))
    labels = Enum.map([0, 5, 12], fn
      0 -> "none"
      n when n > 10 -> :many
      n -> n
    end)
    IO.inspect(labels)
  end
end

MixedPlain.main()
