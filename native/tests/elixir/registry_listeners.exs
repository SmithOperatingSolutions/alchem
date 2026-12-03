defmodule RegistryListeners do
  def listen(n) do
    receive do
      {:register, registry, key, pid, value} ->
        IO.inspect({:register, registry, key, pid == self(), value})
        listen(n - 1)
      {:unregister, registry, key, _pid} ->
        IO.inspect({:unregister, registry, key})
        listen(n - 1)
    after
      300 -> IO.puts("quiet")
    end
  end

  def drain() do
    receive do
      {:register, registry, key, _, value} ->
        IO.inspect({:register, registry, key, value})
        drain()
      {:unregister, registry, key, _} ->
        IO.inspect({:unregister, registry, key})
        drain()
    after
      100 -> :ok
    end
  end

  def main do
    Process.register(self(), :watcher)
    {:ok, _} = Registry.start_link(keys: :unique, name: Names, listeners: [:watcher])
    {:ok, _} = Registry.register(Names, "a", 1)
    {:ok, _} = Registry.register(Names, "b", 2)
    :ok = Registry.unregister(Names, "a")
    worker = spawn(fn ->
      Registry.register(Names, "c", 3)
      Process.sleep(20)
    end)
    Process.sleep(100)
    IO.inspect(Process.alive?(worker))
    listen(10)
    {:ok, _} = Registry.start_link(keys: :duplicate, name: Dups, listeners: [:watcher])
    :ok = Registry.unregister(Dups, "never")
    {:ok, _} = Registry.register(Dups, "a", 1)
    {:ok, _} = Registry.register(Dups, "a", 2)
    :ok = Registry.unregister(Dups, "a")
    :ok = Registry.unregister(Dups, "zz")
    drain()
  end
end

RegistryListeners.main()
