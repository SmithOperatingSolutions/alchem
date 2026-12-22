# What Agent, GenServer, Task and Supervisor start used as the pids they
# are in Elixir, by pid and by name, and spawn_monitor.
defmodule ProcessesNamed do
  defmodule Counter do
    use GenServer
    def init(n), do: {:ok, n}
    def handle_call(:get, _from, n), do: {:reply, n, n}
    def handle_info(:tick, n), do: {:noreply, n + 1}
  end

  def down(ref) do
    receive do
      {:DOWN, ^ref, :process, _, why} -> why
    after
      5000 -> :late
    end
  end

  def monitors() do
    {pid, ref} = spawn_monitor(fn -> exit(:boom) end)
    receive do
      {:DOWN, ^ref, :process, ^pid, why} -> IO.inspect(why)
    end
    {:ok, server} = GenServer.start_link(Counter, 3)
    send(server, :tick)
    IO.inspect(GenServer.call(server, :get))
    watched = Process.monitor(server)
    GenServer.stop(server)
    receive do
      {:DOWN, ^watched, :process, ^server, why} -> IO.inspect(why)
    end
    {:ok, agent} = Agent.start_link(fn -> 1 end)
    seen = Process.monitor(agent)
    IO.inspect({Process.alive?(agent), Agent.stop(agent), down(seen), Process.alive?(agent)})
    {:ok, sup} = Supervisor.start_link([{Agent, fn -> 3 end}], strategy: :one_for_one)
    over = Process.monitor(sup)
    IO.inspect({Process.alive?(sup), Supervisor.stop(sup), down(over), Process.alive?(sup)})
    {:ok, task} = Task.start(fn -> :ok end)
    IO.inspect(down(Process.monitor(task)) in [:normal, :noproc])
  end

  def exits() do
    Process.flag(:trap_exit, true)
    {:ok, agent} = Agent.start_link(fn -> 1 end)
    Agent.stop(agent)
    receive do
      {:EXIT, ^agent, why} -> IO.inspect(why)
    end
    {:ok, other} = Agent.start_link(fn -> 1 end)
    Agent.stop(other, :shutdown)
    receive do
      {:EXIT, ^other, why} -> IO.inspect(why)
    end
    {:ok, killed} = GenServer.start_link(Counter, 0)
    Process.exit(killed, :kill)
    receive do
      {:EXIT, from, why} -> IO.inspect({from == killed, why})
    end
  end

  # The reason an agent ends for, as who watches it is told.
  def ended(agent, stop) do
    ref = Process.monitor(agent)
    IO.inspect(stop.())
    receive do
      {:DOWN, ^ref, :process, ^agent, why} -> IO.inspect(why)
    end
  end

  def names() do
    {:ok, _} = Registry.start_link(keys: :unique, name: Names)
    {:ok, first} = GenServer.start_link(Counter, 1, name: :first)
    {:ok, second} = GenServer.start_link(Counter, 2, name: {:via, Registry, {Names, "second"}})
    IO.inspect({GenServer.whereis(:first) == first, GenServer.whereis({:via, Registry, {Names, "second"}}) == second})
    IO.inspect({GenServer.whereis(first) == first, GenServer.whereis(:nobody), Process.whereis(:first) == first})
    IO.inspect(GenServer.call({:via, Registry, {Names, "second"}}, :get))
    {:ok, _} = Agent.start_link(fn -> 1 end, name: :tally)
    Agent.get_and_update(:tally, fn n -> {n, n + 1} end)
    Agent.update(:tally, &(&1 + 1), 1000)
    IO.inspect({Agent.get(:tally, & &1, 1000), Agent.stop(:tally), Process.whereis(:tally)})
    {:ok, _} = Agent.start(fn -> 5 end, name: :tally)
    IO.inspect(Agent.get_and_update(:tally, fn n -> {n, n * 2} end, 1000))
    IO.inspect({Agent.stop(:tally, :normal), Process.whereis(:tally)})
    {:ok, named} = Agent.start(fn -> 6 end, name: :tally)
    ended(named, fn -> Agent.stop(:tally, :shutdown, 1000) end)
    {:ok, one} = Agent.start(fn -> 7 end)
    ended(one, fn -> Agent.stop(one, :shutdown) end)
    {:ok, other} = Agent.start(fn -> 8 end)
    ended(other, fn -> Agent.stop(other, :normal, 1000) end)
    {:ok, small} = DynamicSupervisor.start_link(max_children: 1)
    {:ok, _} = DynamicSupervisor.start_child(small, {Agent, fn -> 1 end})
    IO.inspect(DynamicSupervisor.start_child(small, {Agent, fn -> 1 end}))
  end

  def main() do
    monitors()
    exits()
    names()
  end
end

ProcessesNamed.main()
