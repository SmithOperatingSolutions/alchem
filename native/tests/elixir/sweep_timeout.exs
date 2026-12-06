defmodule Timeout do
  def ask(pid) do
    send(pid, {:ping, self()})
    receive do
      :pong -> :ok
    after
      100 -> :timeout
    end
  end
end

defmodule SweepTimeout do
  def main do
    responder = spawn(fn -> receive do {:ping, from} -> send(from, :pong) end end)
    IO.inspect(Timeout.ask(responder))
    IO.inspect(Timeout.ask(responder))
  end
end

SweepTimeout.main()
