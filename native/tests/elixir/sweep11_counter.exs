defmodule Counter do
  use GenServer
  def start_link(n), do: GenServer.start_link(__MODULE__, n)
  def inc(pid), do: GenServer.cast(pid, :inc)
  def get(pid), do: GenServer.call(pid, :get)
  @impl true
  def init(n), do: {:ok, n}
  @impl true
  def handle_cast(:inc, n), do: {:noreply, n + 1}
  @impl true
  def handle_call(:get, _from, n), do: {:reply, n, n}
end

defmodule Sweep11Counter do
  def main do
    {:ok, pid} = Counter.start_link(10)
    Enum.each(1..5, fn _ -> Counter.inc(pid) end)
    IO.inspect(Counter.get(pid))
  end
end

Sweep11Counter.main()
