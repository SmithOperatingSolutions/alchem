defmodule Main do
  def main do
    {:ok, _} = Registry.start_link(keys: :unique, name: Locks)
    IO.inspect(Registry.lock(Locks, :job, fn -> :inside end))
    parent = self()
    first = Task.async(fn ->
      Registry.lock(Locks, :job, fn ->
        send(parent, :holding)
        Process.sleep(100)
        send(parent, :released)
        :first
      end)
    end)
    receive do
      :holding -> IO.puts("first holds the lock")
    end
    second = Task.async(fn ->
      Registry.lock(Locks, :job, fn ->
        send(parent, :second_in)
        :second
      end)
    end)
    receive do
      :released -> IO.puts("first let go")
    end
    receive do
      :second_in -> IO.puts("then the second ran")
    end
    IO.inspect({Task.await(first), Task.await(second)})
    IO.inspect(Registry.lock(Locks, :other, fn -> 1 + 1 end))
    IO.inspect(Registry.count(Locks))
    failed = try do
      Registry.lock(Locks, :job, fn -> if Registry.count(Locks) == 0, do: raise("inside the lock"), else: :never end)
    rescue
      _ -> :raised
    end
    IO.inspect(failed)
    IO.inspect(Registry.lock(Locks, :job, fn -> :free_again end))
  end
end

Main.main()
