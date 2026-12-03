Logger.configure(level: :none)

defmodule Worker do
  use GenServer

  def start_link(prefix, n), do: GenServer.start_link(__MODULE__, {prefix, n})

  def init({prefix, n}) do
    IO.puts("started " <> prefix <> Integer.to_string(n))
    {:ok, {prefix, n}}
  end

  def handle_call(:get, _from, state), do: {:reply, state, state}
end

defmodule Pair do
  use GenServer

  def start_link(prefix, scale, n), do: GenServer.start_link(__MODULE__, prefix <> Integer.to_string(n * scale))

  def init(text) do
    IO.puts("pair " <> text)
    {:ok, text}
  end

  def handle_call(:get, _from, text), do: {:reply, text, text}
end

defmodule Pool do
  use DynamicSupervisor

  def start_link(prefix), do: DynamicSupervisor.start_link(__MODULE__, prefix, name: __MODULE__)

  def init(prefix), do: DynamicSupervisor.init(strategy: :one_for_one, extra_arguments: [prefix])
end

defmodule ExtraArguments do
  def main do
    {:ok, _} = Pool.start_link("worker-")
    {:ok, a} = DynamicSupervisor.start_child(Pool, {Worker, 1})
    {:ok, _} = DynamicSupervisor.start_child(Pool, {Worker, 2})
    Process.exit(a, :kill)
    Process.sleep(100)
    IO.inspect(DynamicSupervisor.count_children(Pool)[:active])

    {:ok, sup} = DynamicSupervisor.start_link(strategy: :one_for_one, extra_arguments: ["n=", 10])
    {:ok, _} = DynamicSupervisor.start_child(sup, {Pair, 4})
    {:ok, _} = DynamicSupervisor.start_child(sup, Supervisor.child_spec({Pair, 5}, restart: :temporary))
    IO.inspect(DynamicSupervisor.count_children(sup)[:specs])
  end
end

ExtraArguments.main()
