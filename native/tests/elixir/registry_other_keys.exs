# A registry asked for a key of another type than it holds has no such key:
# [] and :ok, 0, :error and no call, as for any key that is not there. Keys
# of several types in one registry are each their own. Written as Elixir.
defmodule Desk do
  @spec named(atom(), String.t()) :: [{pid(), integer()}]
  def named(desk, key), do: Registry.lookup(desk, key)

  @spec numbered(atom(), integer()) :: [{pid(), integer()}]
  def numbered(desk, key), do: Registry.lookup(desk, key)

  def sit(desk, key, n), do: Registry.register(desk, key, n)
  def sit_at(desk, key, n), do: Registry.register(desk, key, n)
  def values(entries), do: Enum.map(entries, fn {_, n} -> n * 10 end)
end

defmodule Room do
  use GenServer

  def init(n), do: {:ok, n}
  def handle_call(:get, _from, n), do: {:reply, n, n}
end

defmodule Main do
  def main() do
    {:ok, _} = Registry.start_link(keys: :unique, name: :desk)
    {:ok, _} = Registry.register(:desk, "a", 1)
    IO.inspect(Registry.lookup(:desk, :a))
    IO.inspect(Registry.lookup(:desk, 5))
    IO.inspect(Registry.lookup(:desk, {:a, 1}))
    IO.inspect(Registry.unregister(:desk, :a))
    IO.inspect(Registry.unregister(:desk, 7))
    IO.inspect(Registry.values(:desk, 1.5, self()))
    IO.inspect(Registry.count_match(:desk, :a, 1))
    IO.inspect(Registry.match(:desk, 3, 1))
    IO.inspect(Registry.update_value(:desk, :a, fn n -> n + 1 end))
    IO.inspect(Registry.dispatch(:desk, 9, fn _ -> IO.puts("called") end))
    IO.inspect(Registry.unregister_match(:desk, :a, 1))
    IO.inspect(Registry.keys(:desk, self()))
    IO.inspect(Desk.values(Registry.lookup(:desk, "a")))

    {:ok, _} = Registry.start_link(keys: :unique, name: :both)
    {:ok, _} = Desk.sit(:both, "5", 1)
    {:ok, _} = Desk.sit_at(:both, 5, 2)
    IO.inspect(Desk.values(Desk.named(:both, "5")))
    IO.inspect(Desk.values(Desk.numbered(:both, 5)))
    IO.inspect(Desk.named(:both, "6"))
    IO.inspect(Desk.numbered(:both, 6))
    IO.inspect(Registry.unregister(:both, 5))
    IO.inspect(Desk.numbered(:both, 5))
    IO.inspect(Registry.count(:both))

    {:ok, _} = Registry.start_link(keys: :unique, name: Rooms)
    {:ok, _} = GenServer.start_link(Room, 7, name: {:via, Registry, {Rooms, "a"}})
    {:ok, _} = GenServer.start_link(Room, 8, name: {:via, Registry, {Rooms, 1}})
    IO.inspect(GenServer.call({:via, Registry, {Rooms, "a"}}, :get))
    IO.inspect(GenServer.call({:via, Registry, {Rooms, 1}}, :get))
    IO.inspect(GenServer.whereis({:via, Registry, {Rooms, :a}}))
    IO.inspect(length(Registry.lookup(Rooms, 1)))
  end
end

Main.main()
