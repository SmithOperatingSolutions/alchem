defmodule Bank do
  def start, do: spawn(fn -> loop(0) end)
  def loop(balance) do
    receive do
      {:deposit, amount} -> loop(balance + amount)
      {:balance, from} ->
        send(from, {:balance, balance})
        loop(balance)
    end
  end
end

defmodule ActorTags do
  def main do
    pid = Bank.start()
    send(pid, {:deposit, 50})
    send(pid, {:balance, self()})
    receive do
      {:balance, b} -> IO.puts("balance #{b}")
    end
  end
end

ActorTags.main()
