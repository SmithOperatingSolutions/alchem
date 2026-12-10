Logger.configure(level: :none)

defmodule Worker do
  use GenServer

  def start_link(n), do: GenServer.start_link(__MODULE__, n)

  def init(n), do: {:ok, n}

  def handle_call(:get, _from, n), do: {:reply, n, n}

  def handle_cast(:crash, _n), do: raise("boom")
  def handle_cast(:stop, n), do: {:stop, :normal, n}
end

defmodule Pool do
  use DynamicSupervisor

  def start_link(max), do: DynamicSupervisor.start_link(__MODULE__, max, name: __MODULE__)

  def init(max), do: DynamicSupervisor.init(strategy: :one_for_one, max_children: max)
end

defmodule Main do
  def running(list) do
    length(Enum.filter(list, fn {_, child, _, _} ->
      case child do
        p when is_pid(p) -> Process.alive?(p)
        _ -> false
      end
    end))
  end

  def main do
    {:ok, sup} = DynamicSupervisor.start_link(strategy: :one_for_one)
    IO.inspect(DynamicSupervisor.count_children(sup)[:specs])
    {:ok, _} = DynamicSupervisor.start_child(sup, {Worker, 1})
    {:ok, b} = DynamicSupervisor.start_child(sup, {Worker, 2})
    IO.inspect(Enum.map(DynamicSupervisor.which_children(sup), fn {id, _, type, modules} -> {id, type, modules} end))
    counts = DynamicSupervisor.count_children(sup)
    IO.inspect({counts[:specs], counts[:active], counts[:workers], counts[:supervisors]})
    IO.inspect(running(DynamicSupervisor.which_children(sup)))
    IO.inspect(DynamicSupervisor.terminate_child(sup, b))
    IO.inspect(DynamicSupervisor.terminate_child(sup, b))
    IO.inspect(DynamicSupervisor.count_children(sup)[:specs])
    {:ok, _} = DynamicSupervisor.start_child(sup, Supervisor.child_spec({Worker, 3}, restart: :temporary))
    IO.inspect(DynamicSupervisor.count_children(sup)[:specs])
    IO.inspect(DynamicSupervisor.stop(sup))

    {:ok, _} = Pool.start_link(1)
    case DynamicSupervisor.start_child(Pool, {Worker, 5}) do
      {:ok, _} -> IO.puts("started")
      _ -> IO.puts("not started")
    end
    IO.inspect(DynamicSupervisor.start_child(Pool, {Worker, 6}))
    IO.inspect(length(DynamicSupervisor.which_children(Pool)))
    [{_, held, _, _}] = DynamicSupervisor.which_children(Pool)
    case held do
      p when is_pid(p) ->
        IO.inspect(DynamicSupervisor.terminate_child(Pool, p))
        IO.inspect(DynamicSupervisor.terminate_child(Pool, p))
      _ -> IO.puts("no child")
    end
    IO.inspect(length(DynamicSupervisor.which_children(Pool)))
    IO.inspect(DynamicSupervisor.stop(Pool))
  end
end

Main.main()
