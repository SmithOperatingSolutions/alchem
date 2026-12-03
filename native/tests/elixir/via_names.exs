defmodule Counter do
  use GenServer

  def start_link(id) do
    GenServer.start_link(__MODULE__, 0, name: {:via, Registry, {Counters, id}})
  end

  def init(n) do
    {:ok, n}
  end

  def handle_call(:get, _from, n) do
    {:reply, n, n}
  end

  def handle_cast({:add, k}, n) do
    {:noreply, n + k}
  end
end

defmodule Main do
  def main() do
    {:ok, _} = Registry.start_link(keys: :unique, name: Counters)
    {:ok, _} = Counter.start_link("a")
    {:ok, _} = Counter.start_link("b")
    GenServer.cast({:via, Registry, {Counters, "a"}}, {:add, 5})
    IO.inspect(GenServer.call({:via, Registry, {Counters, "a"}}, :get))
    IO.inspect(GenServer.call({:via, Registry, {Counters, "b"}}, :get))
    IO.inspect(length(Registry.lookup(Counters, "a")))
    case Counter.start_link("a") do
      {:error, {:already_started, _}} -> IO.puts("already started")
      _ -> IO.puts("started twice")
    end
  end
end

Main.main()
