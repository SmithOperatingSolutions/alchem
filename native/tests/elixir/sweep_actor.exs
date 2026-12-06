defmodule Bank do
  def start, do: spawn(fn -> loop(0) end)
  defp loop(balance) do
    receive do
      {:deposit, amount} -> loop(balance + amount)
      {:balance, from} ->
        send(from, {:total, balance})
        loop(balance)
      :stop -> :ok
    end
  end
end

defmodule SweepActor do
  def main do
    pid = Bank.start()
    send(pid, {:deposit, 50})
    send(pid, {:deposit, 25})
    send(pid, {:balance, self()})
    receive do
      {:total, b} -> IO.puts("balance #{b}")
    after
      1000 -> IO.puts("timeout")
    end
    send(pid, :stop)
  end
end

SweepActor.main()
