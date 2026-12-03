defmodule Main do
  def main() do
    {:ok, counter} = Agent.start_link(fn -> 0 end)
    Agent.update(counter, fn n -> n + 1 end)
    IO.inspect(Agent.get(counter, fn n -> n end))
    {:ok, named} = Agent.start(fn -> [:a] end, name: :items)
    IO.inspect(Agent.get(named, fn l -> l end))
    case Agent.start(fn -> [:x] end, name: :items) do
      {:error, {:already_started, other}} -> IO.inspect(other == named)
      {:ok, _} -> IO.puts("started twice")
      _ -> IO.puts("refused")
    end
    case Agent.start_link(fn -> 1 end) do
      {:ok, a} -> IO.inspect(Agent.get(a, fn n -> n + 1 end))
      _ -> IO.puts("failed")
    end

    {:ok, _task} = Task.start(fn -> :done end)
    IO.puts("task started")
    {:ok, _linked} = Task.start_link(fn -> Process.sleep(10) end)
    IO.puts("linked task started")

    running = Task.async(fn ->
      Process.sleep(200)
      :slept
    end)
    IO.inspect(Task.yield(running, 10))
    IO.inspect(Task.yield(running, 1000))
    quick = Task.async(fn -> 42 end)
    case Task.yield(quick, 1000) do
      {:ok, v} -> IO.inspect(v + 1)
      {:exit, _} -> IO.puts("exited")
      nil -> IO.puts("still running")
    end
    slow = Task.async(fn -> Process.sleep(500) end)
    case Task.yield(slow, 5) do
      nil -> IO.puts("still running")
      _ -> IO.puts("over")
    end

  end
end

Main.main()
