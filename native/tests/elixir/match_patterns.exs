defmodule Main do
  def main do
    {:ok, _} = Registry.start_link(keys: :duplicate, name: Subs)
    {:ok, _} = Registry.register(Subs, "topic", 1)
    {:ok, _} = Registry.register(Subs, "topic", 2)
    {:ok, _} = Registry.register(Subs, "topic", 2)
    IO.inspect(length(Registry.match(Subs, "topic", 2)))
    IO.inspect(Registry.count_match(Subs, "topic", 1))
    wanted = 2
    IO.inspect(Registry.count_match(Subs, "topic", wanted))
    Registry.unregister_match(Subs, "topic", 2)
    IO.inspect(Registry.lookup(Subs, "topic") |> Enum.map(fn {_, v} -> v end))
    Registry.unregister_match(Subs, "topic", :_)
    IO.inspect(Registry.lookup(Subs, "topic") |> Enum.map(fn {_, v} -> v end))

    {:ok, _} = Registry.start_link(keys: :duplicate, name: Pairs)
    {:ok, _} = Registry.register(Pairs, :k, {:a, 1})
    {:ok, _} = Registry.register(Pairs, :k, {:b, 2})
    {:ok, _} = Registry.register(Pairs, :k, {:a, 3})
    {:ok, _} = Registry.register(Pairs, :k, {:c, 0})
    IO.inspect(Registry.count_match(Pairs, :k, {:a, :_}))
    IO.inspect(Registry.count_match(Pairs, :k, {:_, :"$1"}, [{:>=, :"$1", 2}]))
    IO.inspect(Registry.match(Pairs, :k, {:_, :"$1"}, [{:<, :"$1", 1}]) |> Enum.map(fn {_, v} -> v end))
    Registry.unregister_match(Pairs, :k, {:a, :_})
    IO.inspect(Registry.lookup(Pairs, :k) |> Enum.map(fn {_, v} -> v end))
    Registry.unregister_match(Pairs, :k, {:_, :"$1"}, [{:>, :"$1", 1}])
    IO.inspect(Registry.lookup(Pairs, :k) |> Enum.map(fn {_, v} -> v end))
  end
end

Main.main()
