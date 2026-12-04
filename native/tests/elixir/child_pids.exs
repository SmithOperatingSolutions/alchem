defmodule Worker do
  use GenServer
  def start_link(n), do: GenServer.start_link(__MODULE__, n)
  def init(n), do: {:ok, n}
  def handle_call(:get, _from, n), do: {:reply, n, n}
  def handle_cast({:add, k}, n), do: {:noreply, n + k}
end

defmodule Main do
  def main do
    {:ok, sup} = DynamicSupervisor.start_link(strategy: :one_for_one)
    {:ok, pid} = DynamicSupervisor.start_child(sup, {Worker, 5})
    GenServer.cast(pid, {:add, 2})
    IO.inspect(GenServer.call(pid, :get))
    IO.inspect(DynamicSupervisor.count_children(sup)[:active])
  end
end

Main.main()
