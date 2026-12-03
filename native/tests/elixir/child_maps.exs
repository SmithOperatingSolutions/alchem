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

defmodule Main do
  def main do
    children = [
      %{id: Counter, start: {Counter, :start_link, [3]}},
      %{
        id: :items,
        start: {Stack, :start_link, [[:a, :b]]},
        restart: :transient,
        shutdown: :brutal_kill,
        type: :worker
      }
    ]
    {:ok, sup} = Supervisor.start_link(children, strategy: :one_for_one)
    IO.inspect(Enum.map(Supervisor.which_children(sup), fn {id, _, type, modules} -> {id, type, modules} end))
    IO.inspect(GenServer.call(Counter, :get))
    IO.inspect(GenServer.call(Stack, :size))
    GenServer.cast(Counter, :crash)
    Process.sleep(50)
    IO.inspect(GenServer.call(Counter, :get))
    case Supervisor.start_child(sup, %{id: :later, start: {Counter, :start_link, [9]}, restart: :temporary}) do
      {:error, {:already_started, _}} -> IO.puts("already started")
      _ -> IO.puts("started")
    end
    IO.inspect(Supervisor.count_children(sup)[:specs])
    IO.inspect(Supervisor.stop(sup))
  end
end

Main.main()
