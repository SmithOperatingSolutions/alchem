defmodule Counter do
  use GenServer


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
  def main do
    {:ok, _} = GenServer.start_link(Counter, 1, name: :first)
    {:ok, _} = GenServer.start_link(Counter, 10, name: {:global, :second})
    GenServer.cast(:first, {:add, 2})
    GenServer.cast({:global, :second}, {:add, 5})
    IO.inspect(GenServer.call(:first, :get))
    IO.inspect(GenServer.call({:global, :second}, :get))
    IO.inspect(GenServer.multi_call(:first, :get))
    IO.inspect(GenServer.abcast(:first, {:add, 1}))
    IO.inspect(GenServer.call(:first, :get))
    case GenServer.start_link(Counter, 0, name: :first) do
      {:error, {:already_started, _}} -> IO.puts("already started")
      _ -> IO.puts("started")
    end
  end
end

Main.main()
