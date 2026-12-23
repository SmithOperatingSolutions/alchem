# An agent, a registry and a server found by a name a variable holds: the
# types of what the name stands for are written on the functions that read
# it (or known of the name), and are what they hold. Written as Elixir.
defmodule Tally do
  use Agent

  def start(name, from), do: Agent.start_link(fn -> from end, name: name)

  @spec shown(integer()) :: String.t()
  def shown(n), do: "<#{n}>"

  @spec raised(integer(), integer()) :: integer()
  def raised(n, by), do: n + by

  @spec taken(integer()) :: {integer(), integer()}
  def taken(n), do: {n, 0}

  def text(name), do: Agent.get(name, &shown/1)
  def add(name, by), do: Agent.update(name, &raised(&1, by))
  def later(name), do: Agent.cast(name, &raised(&1, 100))
  def take(name), do: Agent.get_and_update(name, &taken/1)
end

defmodule Store do
  @spec empty() :: %{String.t() => integer()}
  def empty(), do: %{}

  @spec count(%{String.t() => integer()}) :: integer()
  def count(m), do: map_size(m)

  def start(name), do: Agent.start_link(&empty/0, name: name)
  def size(name), do: Agent.get(name, &count/1)
end

defmodule Seats do
  @spec holders(atom(), String.t()) :: [{pid(), integer()}]
  def holders(registry, key), do: Registry.lookup(registry, key)

  def start(registry), do: Registry.start_link(keys: :unique, name: registry)
  def sit(registry, key, n), do: Registry.register(registry, key, n)
end

defmodule Echo do
  use GenServer

  def start_link(opts), do: GenServer.start_link(__MODULE__, 1, opts)
  def init(n), do: {:ok, n}
  def handle_call(:get, _from, n), do: {:reply, n, n + 1}
end

defmodule Main do
  def main() do
    {:ok, _} = Tally.start(:first, 5)
    {:ok, _} = Tally.start(:second, 50)
    IO.puts(Tally.text(:first))
    Tally.add(:first, 2)
    Tally.later(:first)
    IO.puts(Tally.text(:first))
    IO.inspect(Tally.take(:first))
    IO.puts(Tally.text(:first) <> Tally.text(:second))

    {:ok, _} = Store.start(:store)
    IO.inspect(Store.size(:store))

    {:ok, _} = Seats.start(:seats)
    {:ok, _} = Seats.sit(:seats, "a", 1)
    IO.inspect(Enum.map(Seats.holders(:seats, "a"), fn {pid, n} -> {pid == self(), n} end))
    IO.inspect(Seats.holders(:seats, "b"))

    {:ok, echo} = Echo.start_link(name: :echo)
    IO.inspect(GenServer.call(echo, :get))
    {:ok, plain} = Echo.start_link([])
    IO.inspect(GenServer.call(plain, :get))
    IO.inspect(GenServer.call(echo, :get))
  end
end

Main.main()
