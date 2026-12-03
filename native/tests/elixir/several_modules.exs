defmodule Greeting do
  def hello(name) do
    "Hello, " <> name <> "!"
  end
end

defmodule Point do
  defstruct x: 0, y: 0
end

defmodule Tally do
  use GenServer

  @type request :: :total
  @type change :: {:add, integer}

  def start_link(n) do
    GenServer.start_link(__MODULE__, n)
  end

  def init(n) do
    {:ok, n}
  end

  def handle_call(:total, _from, n) do
    {:reply, n, n}
  end

  def handle_cast({:add, k}, n) do
    {:noreply, n + k}
  end
end

defmodule SeveralModules do
  def shifted(p, by) do
    %Point{p | x: p.x + by}
  end

  def main() do
    IO.puts(Greeting.hello("modules"))
    IO.inspect(%Point{x: 3})
    IO.inspect(shifted(%Point{x: 3}, 2))
    {:ok, tally} = Tally.start_link(1)
    GenServer.cast(tally, {:add, 41})
    IO.inspect(GenServer.call(tally, :total))
  end
end

SeveralModules.main()
