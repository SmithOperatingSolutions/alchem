defmodule Srv do
  use GenServer
  def start_link(n), do: GenServer.start_link(__MODULE__, n, name: {:via, Registry, {Sessions, "srv"}})
  def init(n), do: {:ok, n}
  def handle_call(:get, _from, n), do: {:reply, n, n}
end

defmodule Tree do
  use Supervisor
  def start_link(arg), do: Supervisor.start_link(__MODULE__, arg, name: __MODULE__)

  def init(n) do
    children = [{Registry, keys: :unique, name: Sessions}, {Srv, n}]
    Supervisor.init(children, strategy: :rest_for_one)
  end
end

defmodule Main do
  def shown(s) do
    for {id, child, type, modules} <- Supervisor.which_children(s) do
      IO.inspect({id, child == :undefined, type, modules})
    end

    counts = Supervisor.count_children(s)
    IO.inspect({counts.specs, counts.active, counts.supervisors, counts.workers})
  end

  def main do
    children = [
      {Registry, keys: :unique, name: Names},
      Supervisor.child_spec({Registry, keys: :duplicate, name: Topics}, id: :topics),
      {Task.Supervisor, name: Tasks},
      {Agent, fn -> 5 end},
      {Tree, 7}
    ]

    {:ok, s} = Supervisor.start_link(children, strategy: :one_for_one)
    shown(s)
    IO.inspect(length(Registry.lookup(Sessions, "srv")))
    {:ok, _} = Registry.register(Names, "a", 1)
    IO.inspect(Registry.count(Names))
    :ok = Registry.unregister(Names, "a")
    # The registry stops alone, and starts again empty.
    IO.inspect(Supervisor.terminate_child(s, Names))
    shown(s)
    {:ok, _} = Supervisor.restart_child(s, Names)
    IO.inspect(Registry.count(Names))
    {:ok, _} = Registry.register(Names, "b", 2)
    IO.inspect(Registry.count(Names))
    :ok = Registry.unregister(Names, "b")
    IO.inspect(Supervisor.stop(s))
    IO.puts("stopped")
    {:ok, s} = Supervisor.start_link([{Registry, keys: :unique, name: Names}], strategy: :one_for_one)
    IO.inspect(Registry.count(Names))
    IO.inspect(Supervisor.stop(s))
  end
end

Main.main()
