defmodule Srv do
  use GenServer
  def init(n), do: {:ok, n}
  def handle_call(:get, _from, n), do: {:reply, n, n}
end

defmodule Main do
  def told() do
    receive do
      {:EXIT, _, why} -> IO.inspect({:exit, why})
    after
      300 -> IO.puts("none")
    end
  end

  def main do
    Process.flag(:trap_exit, true)
    {:ok, a} = GenServer.start_link(Srv, 1)
    GenServer.stop(a)
    told()
    {:ok, c} = GenServer.start_link(Srv, 1)
    GenServer.stop(c, :shutdown)
    told()
    {:ok, b} = Agent.start_link(fn -> 0 end)
    Agent.stop(b)
    told()
  end
end

Main.main()
