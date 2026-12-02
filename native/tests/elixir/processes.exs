defmodule Processes do
  use GenServer

  def init(n), do: {:ok, n}

  def handle_call(:read, _from, n), do: {:reply, n, n}

  def main do
    me = self()
    other = spawn(fn -> :ok end)
    IO.inspect(Regex.match?(~r/^#PID<0\.\d+\.0>$/, inspect(me)))
    IO.inspect({me == me, me == other, me != other})
    {:ok, server} = GenServer.start(Processes, 1, name: Processes)
    IO.inspect(Regex.match?(~r/^\{:ok, #PID<0\.\d+\.0>\}$/, inspect({:ok, server})))
    IO.inspect(GenServer.whereis(Processes) == server)
    {:ok, second} = GenServer.start(Processes, 2)
    IO.inspect({server == second, [server, second] == [server, second]})
  end
end

Processes.main()
