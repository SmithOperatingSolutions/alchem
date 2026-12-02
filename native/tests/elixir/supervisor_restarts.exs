Logger.configure(level: :none)

for name <- [First, Second, Third] do
  defmodule name do
    use GenServer

    def start_link(n), do: GenServer.start_link(__MODULE__, n, name: __MODULE__)

    def init(n), do: {:ok, n}

    def handle_call(:get, _from, n), do: {:reply, n, n}

    def handle_cast(:crash, _n), do: raise("boom")
    def handle_cast(:stop, n), do: {:stop, :normal, n}
  end
end

defmodule Main do
  def main do
    Process.flag(:trap_exit, true)
    children = [{First, 1}, {Second, 2}, {Third, 3}]
    {:ok, sup} = Supervisor.start_link(children, strategy: :rest_for_one, max_restarts: 2, max_seconds: 5)
    first = GenServer.whereis(First)
    second = GenServer.whereis(Second)
    third = GenServer.whereis(Third)
    GenServer.cast(Second, :crash)
    Process.sleep(50)
    IO.inspect({GenServer.whereis(First) == first, GenServer.whereis(Second) == second, GenServer.whereis(Third) == third})
    IO.inspect({GenServer.call(First, :get), GenServer.call(Second, :get), GenServer.call(Third, :get)})
    IO.inspect(Supervisor.stop(sup))

    specs = [Supervisor.child_spec({First, 10}, restart: :transient), Supervisor.child_spec({Second, 20}, restart: :temporary)]
    {:ok, again} = Supervisor.start_link(specs, strategy: :one_for_one)
    GenServer.cast(First, :stop)
    GenServer.cast(Second, :crash)
    Process.sleep(50)
    IO.inspect(Supervisor.which_children(again))
    IO.inspect(Supervisor.count_children(again)[:specs])
    case Supervisor.restart_child(again, First) do
      {:ok, _} -> IO.puts("restarted")
      _ -> IO.puts("not restarted")
    end
    IO.inspect(GenServer.call(First, :get))
    IO.inspect(Supervisor.stop(again))

    {:ok, _} = Supervisor.start_link([{Third, 0}], strategy: :one_for_one, max_restarts: 1, max_seconds: 5, name: :limited)
    GenServer.cast(Third, :crash)
    Process.sleep(50)
    IO.inspect(GenServer.call(Third, :get))
    GenServer.cast(Third, :crash)
    Process.sleep(50)
    IO.inspect(GenServer.whereis(Third) == nil)
    case Supervisor.start_link([], strategy: :one_for_one, name: :limited) do
      {:ok, _} -> IO.puts("the name is free")
      _ -> IO.puts("the name is taken")
    end
  end
end

Main.main()
