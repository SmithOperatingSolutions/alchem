defmodule Main do
  def lookup_room(name) do
    Enum.map(Registry.lookup(Rooms, name), fn {_, value} -> value end)
  end

  def main() do
    {:ok, _} = Registry.start_link(keys: :duplicate, name: Rooms)
    {:ok, _} = Registry.start_link(keys: :unique, name: Names)
    {:ok, _} = Registry.register(Rooms, "lobby", 1)
    {:ok, _} = Registry.register(Rooms, "lobby", 2)
    IO.inspect(lookup_room("lobby"))
    IO.inspect(Registry.count(Rooms))
    {:ok, _} = Registry.register(Names, :alpha, "first")
    case Registry.register(Names, :alpha, "again") do
      {:error, {:already_registered, _}} -> IO.puts("taken")
      {:ok, _} -> IO.puts("registered twice")
    end
    IO.inspect(Enum.map(Registry.lookup(Names, :alpha), fn {_, v} -> v end))
    IO.inspect(Registry.keys(Names, self()))
    IO.inspect(Registry.values(Rooms, "lobby", self()))
    IO.inspect(Registry.update_value(Names, :alpha, fn v -> v <> "!" end))
    IO.inspect(Registry.update_value(Names, :beta, fn v -> v end))
    IO.inspect(Registry.unregister(Names, :alpha))
    IO.inspect(Registry.lookup(Names, :alpha) == [])
    IO.inspect(Registry.put_meta(Rooms, :owner, "chat"))
    IO.inspect(Registry.meta(Rooms, :owner))
    IO.inspect(Registry.meta(Rooms, :nobody))
    Registry.dispatch(Rooms, "lobby", fn entries ->
      IO.inspect(Enum.map(entries, fn {_, v} -> v * 10 end))
    end)

    {:ok, _} = Agent.start_link(fn -> 0 end, name: Counter)
    Agent.update(Counter, fn n -> n + 5 end)
    IO.inspect(Agent.get(Counter, fn n -> n end))
    IO.inspect(Agent.get_and_update(Counter, fn n -> {n, n * 2} end))
    IO.inspect(Agent.get(Counter, fn n -> n end))
  end
end

Main.main()
