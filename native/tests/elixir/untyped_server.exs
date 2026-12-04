defmodule Counter do
  use GenServer

  def start_link(n), do: GenServer.start_link(__MODULE__, n, name: __MODULE__)
  def add(by), do: GenServer.cast(__MODULE__, {:add, by})
  def value, do: GenServer.call(__MODULE__, :value)

  @impl true
  def init(n), do: {:ok, n}

  @impl true
  def handle_call(:value, _from, n), do: {:reply, n, n}
  def handle_call({:times, k}, _from, n), do: {:reply, n * k, n}

  @impl true
  def handle_cast({:add, by}, n), do: {:noreply, n + by}
  def handle_cast(:reset, _n), do: {:noreply, 0}

  @impl true
  def handle_info(:tick, n) do
    IO.puts("tick at #{n}")
    {:noreply, n + 1}
  end
end

defmodule Stack do
  use GenServer

  def start_link(items), do: GenServer.start_link(__MODULE__, items)

  @impl true
  def init(items), do: {:ok, items}

  @impl true
  def handle_call(:pop, _from, [top | rest]), do: {:reply, top, rest}
  def handle_call(:pop, _from, []), do: {:reply, "empty", []}

  @impl true
  def handle_cast({:push, item}, items), do: {:noreply, [item | items]}
end

defmodule Main do
  def main do
    {:ok, _} = Counter.start_link(5)
    Counter.add(3)
    IO.inspect(Counter.value())
    IO.inspect(GenServer.call(Counter, {:times, 2}))
    send(Counter, :tick)
    GenServer.cast(Counter, :reset)
    IO.inspect(Counter.value())
    {:ok, stack} = Stack.start_link(["a"])
    GenServer.cast(stack, {:push, "b"})
    IO.inspect(GenServer.call(stack, :pop))
    IO.inspect(GenServer.call(stack, :pop))
    IO.inspect(GenServer.call(stack, :pop))
  end
end
Main.main()
