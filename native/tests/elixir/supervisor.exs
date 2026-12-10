Logger.configure(level: :none)

defmodule Counter do
  use GenServer

  def start_link(n), do: GenServer.start_link(__MODULE__, n, name: __MODULE__)

  def init(n), do: {:ok, n}

  def handle_call(:get, _from, n), do: {:reply, n, n}

  def handle_cast(:crash, _n), do: raise("boom")
  def handle_cast({:add, k}, n), do: {:noreply, n + k}
end

defmodule Stack do
  use GenServer

  def start_link(items), do: GenServer.start_link(__MODULE__, items, name: __MODULE__)

  def init(items), do: {:ok, items}

  def handle_call(:size, _from, items), do: {:reply, length(items), items}
end

defmodule Tree do
  use Supervisor

  def start_link(n), do: Supervisor.start_link(__MODULE__, n, name: __MODULE__)

  def init(n) do
    children = [{Counter, n}, {Stack, [:a, :b]}]
    Supervisor.init(children, strategy: :one_for_all, max_restarts: 5)
  end
end

defmodule Main do
  def ids(list) do
    Enum.map(list, fn {id, child, type, modules} ->
      running = case child do
        p when is_pid(p) -> true
        _ -> false
      end
      {id, running, type, modules}
    end)
  end

  def main do
    children = [{Counter, 1}, {Stack, [:a]}]
    {:ok, sup} = Supervisor.start_link(children, strategy: :one_for_one)
    counts = Supervisor.count_children(sup)
    IO.inspect({counts[:active], counts[:workers], counts[:supervisors], counts[:specs]})
    IO.inspect(ids(Supervisor.which_children(sup)))
    GenServer.cast(Counter, {:add, 2})
    IO.inspect(GenServer.call(Counter, :get))

    before = GenServer.whereis(Counter)
    GenServer.cast(Counter, :crash)
    Process.sleep(50)
    IO.inspect({GenServer.call(Counter, :get), GenServer.whereis(Counter) == before})

    IO.inspect(Supervisor.terminate_child(sup, Counter))
    IO.inspect(Supervisor.terminate_child(sup, :nope))
    IO.inspect(Enum.map(ids(Supervisor.which_children(sup)), fn {id, running, _, _} -> {id, running} end))
    IO.inspect(Supervisor.count_children(sup)[:active])
    case Supervisor.restart_child(sup, Counter) do
      {:ok, _} -> IO.inspect(GenServer.call(Counter, :get))
      _ -> IO.puts("not restarted")
    end
    IO.inspect(Supervisor.restart_child(sup, Counter))
    IO.inspect(Supervisor.delete_child(sup, Counter))
    IO.inspect(Supervisor.terminate_child(sup, Counter))
    IO.inspect(Supervisor.delete_child(sup, Counter))
    IO.inspect(Supervisor.restart_child(sup, Counter))
    {:ok, _} = Supervisor.start_child(sup, {Counter, 7})
    IO.inspect(GenServer.call(Counter, :get))
    case Supervisor.start_child(sup, {Counter, 7}) do
      {:error, {:already_started, _}} -> IO.puts("already started")
      _ -> IO.puts("started again")
    end
    case Supervisor.start_child(sup, Supervisor.child_spec({Counter, 8}, id: :other)) do
      {:error, {:already_started, _}} -> IO.puts("the name is taken")
      _ -> IO.puts("started")
    end
    IO.inspect(Supervisor.stop(sup))
    IO.inspect(GenServer.whereis(Counter) == nil)

    {:ok, _} = Supervisor.start_link([{Counter, 4}], strategy: :one_for_one, name: Named)
    IO.inspect(Supervisor.count_children(Named)[:active])
    IO.inspect(Supervisor.terminate_child(Named, Counter))
    case Supervisor.restart_child(Named, Counter) do
      {:ok, _} -> IO.inspect(GenServer.call(Counter, :get))
      _ -> IO.puts("not restarted")
    end
    IO.inspect(Supervisor.terminate_child(Named, Counter))
    IO.inspect(Supervisor.delete_child(Named, Counter))
    {:ok, _} = Supervisor.start_child(Named, {Counter, 5})
    IO.inspect(GenServer.call(Counter, :get))
    IO.inspect(Supervisor.stop(Named, :normal, 5000))
    {:ok, plain} = Supervisor.start_link([{Counter, 6}], strategy: :one_for_one)
    IO.inspect(GenServer.call(Counter, :get))
    IO.inspect(Supervisor.stop(plain, :normal))

    {:ok, _tree} = Tree.start_link(3)
    IO.inspect(GenServer.call(Counter, :get))
    IO.inspect(ids(Supervisor.which_children(Tree)))
    stack = GenServer.whereis(Stack)
    GenServer.cast(Counter, :crash)
    Process.sleep(50)
    IO.inspect({GenServer.whereis(Stack) == stack, GenServer.call(Counter, :get), GenServer.call(Stack, :size)})
    IO.inspect(Supervisor.stop(Tree, :normal))

    {:ok, top} = Supervisor.start_link([{Tree, 4}], strategy: :one_for_one)
    IO.inspect(Supervisor.terminate_child(top, Tree))
    IO.inspect({GenServer.whereis(Counter) == nil, GenServer.whereis(Stack) == nil})
    case Supervisor.restart_child(top, Tree) do
      {:ok, _} -> IO.inspect(GenServer.call(Counter, :get))
      _ -> IO.puts("not restarted")
    end
    case Supervisor.start_child(top, {Tree, 5}) do
      {:error, {:already_started, _}} -> IO.puts("already started")
      _ -> IO.puts("started again")
    end
    IO.inspect(Supervisor.stop(top))
    IO.inspect({GenServer.whereis(Counter) == nil, GenServer.whereis(Stack) == nil})
  end
end

Main.main()
