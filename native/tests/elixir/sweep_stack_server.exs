defmodule Stack2 do
  use GenServer
  def start_link(initial), do: GenServer.start_link(__MODULE__, initial, name: __MODULE__)
  def push(x), do: GenServer.cast(__MODULE__, {:push, x})
  def pop, do: GenServer.call(__MODULE__, :pop)
  def init(stack), do: {:ok, stack}
  def handle_cast({:push, x}, stack), do: {:noreply, [x | stack]}
  def handle_call(:pop, _from, []), do: {:reply, nil, []}
  def handle_call(:pop, _from, [h | t]), do: {:reply, h, t}
end

defmodule SweepStackServer do
  def main do
    {:ok, _} = Stack2.start_link([1])
    Stack2.push(2)
    IO.inspect(Stack2.pop())
    IO.inspect(Stack2.pop())
    IO.inspect(Stack2.pop())
  end
end

SweepStackServer.main()
