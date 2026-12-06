defmodule Store do
  use GenServer
  def start_link(_), do: GenServer.start_link(__MODULE__, %{}, name: __MODULE__)
  def init(state), do: {:ok, state}
  def handle_call({:put, k, v}, _from, state), do: {:reply, :ok, Map.put(state, k, v)}
  def handle_call({:fetch, k}, _from, state), do: {:reply, Map.fetch(state, k), state}
  def handle_call(:keys, _from, state), do: {:reply, Map.keys(state), state}
  def handle_call(:pair, _from, state), do: {:reply, {map_size(state), Map.keys(state)}, state}
end

defmodule ServerStore do
  def main do
    {:ok, _} = Store.start_link([])
    :ok = GenServer.call(Store, {:put, "a", 1})
    IO.inspect(GenServer.call(Store, {:fetch, "a"}))
    IO.inspect(GenServer.call(Store, {:fetch, "z"}))
    IO.inspect(GenServer.call(Store, :keys))
    IO.inspect(GenServer.call(Store, :pair))
  end
end

ServerStore.main()
