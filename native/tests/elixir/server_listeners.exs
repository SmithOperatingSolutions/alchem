defmodule Watcher do
  use GenServer

  def start_link(_), do: GenServer.start_link(__MODULE__, 0, name: __MODULE__)
  def init(n), do: {:ok, n}

  def handle_call(:count, _from, n), do: {:reply, n, n}

  def handle_info({:register, _registry, key, _pid, value}, n) do
    IO.puts("watcher: registered #{key} as #{value}")
    {:noreply, n + 1}
  end

  def handle_info({:unregister, _registry, key, _pid}, n) do
    IO.puts("watcher: unregistered #{key}")
    {:noreply, n + 1}
  end
end

defmodule Main do
  def listen(parent) do
    receive do
      {:register, _registry, key, _pid, value} -> send(parent, {:heard, "plain: registered #{key} as #{value}"})
      {:unregister, _registry, key, _pid} -> send(parent, {:heard, "plain: unregistered #{key}"})
    end

    listen(parent)
  end

  def heard(left) do
    if left > 0 do
      receive do
        {:heard, line} -> IO.puts(line)
      end

      heard(left - 1)
    end
  end

  def main do
    {:ok, _} = Watcher.start_link(0)
    parent = self()
    plain = spawn(fn -> listen(parent) end)
    Process.register(plain, :plain_listener)
    {:ok, _} = Registry.start_link(keys: :unique, name: Names, listeners: [Watcher, :plain_listener])
    {:ok, _} = Registry.register(Names, "a", 1)
    {:ok, _} = Registry.register(Names, "b", 2)
    Registry.unregister(Names, "a")
    IO.inspect(GenServer.call(Watcher, :count))
    heard(3)
  end
end

Main.main()
