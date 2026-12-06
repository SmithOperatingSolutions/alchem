defmodule Counter do
  use Agent
  def start_link(initial), do: Agent.start_link(fn -> initial end, name: __MODULE__)
  def increment, do: Agent.update(__MODULE__, &(&1 + 1))
  def value, do: Agent.get(__MODULE__, & &1)
end

defmodule SweepCounter do
  def main do
    {:ok, _} = Counter.start_link(10)
    Counter.increment()
    Counter.increment()
    IO.inspect(Counter.value())
  end
end

SweepCounter.main()
