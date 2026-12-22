defmodule Kid do
  use GenServer
  def start_link(n), do: GenServer.start_link(__MODULE__, n)
  def init(n), do: {:ok, n}
  def handle_call(:get, _from, n), do: {:reply, n, n}
end

defmodule Main do
  def told do
    receive do
      {:EXIT, _, why} -> IO.inspect(why)
    after
      200 -> IO.puts("nothing")
    end
  end

  def main do
    Process.flag(:trap_exit, true)
    {:ok, s} = Supervisor.start_link([{Kid, 1}], strategy: :one_for_one)
    IO.inspect(Supervisor.stop(s))
    told()
    told()
    {:ok, s} = Supervisor.start_link([{Kid, 1}], strategy: :one_for_one)
    IO.inspect(Supervisor.stop(s, :shutdown))
    told()
    {:ok, d} = DynamicSupervisor.start_link(strategy: :one_for_one)
    IO.inspect(DynamicSupervisor.stop(d))
    told()
    {:ok, d} = Registry.start_link(keys: :unique, name: Names)
    IO.inspect(is_pid(d))
    told()
    {:ok, d} = Task.Supervisor.start_link()
    t = Task.Supervisor.async(d, fn -> 4 end)
    IO.inspect(Task.await(t))
    told()
    IO.inspect(Supervisor.stop(d))
    told()
    {:ok, _} = Task.start_link(fn -> 4 end)
    IO.puts("started")
    told()
  end
end

Main.main()
