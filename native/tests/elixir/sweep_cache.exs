defmodule Cache do
  use GenServer
  def start_link(_), do: GenServer.start_link(__MODULE__, %{}, name: __MODULE__)
  def put(key, value), do: GenServer.cast(__MODULE__, {:put, key, value})
  def get(key), do: GenServer.call(__MODULE__, {:get, key})
  def size, do: GenServer.call(__MODULE__, :size)
  @impl true
  def init(state), do: {:ok, state}
  @impl true
  def handle_cast({:put, key, value}, state), do: {:noreply, Map.put(state, key, value)}
  @impl true
  def handle_call({:get, key}, _from, state), do: {:reply, Map.get(state, key), state}
  def handle_call(:size, _from, state), do: {:reply, map_size(state), state}
end

defmodule SweepCache do
  def main do
    {:ok, _} = Cache.start_link([])
    Cache.put("a", 1)
    Cache.put("b", 2)
    IO.inspect(Cache.get("a"))
    IO.inspect(Cache.get("zz"))
    IO.inspect(Cache.size())
  end
end

SweepCache.main()
