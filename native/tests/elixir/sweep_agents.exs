

defmodule SweepAgents do
  def main do
    {:ok, agent} = Agent.start_link(fn -> %{} end)
    Agent.update(agent, &Map.put(&1, :a, 1))
    Agent.update(agent, fn m -> Map.put(m, :b, 2) end)
    IO.inspect(Enum.sort(Map.to_list(Agent.get(agent, & &1))))
    IO.inspect(Agent.get(agent, &Map.get(&1, :a)))
    tasks = for i <- 1..3, do: Task.async(fn -> i * i end)
    IO.inspect(Task.await_many(tasks))
    IO.inspect(Task.async(fn -> :done end) |> Task.await())
    stream = Task.async_stream(1..3, fn x -> x + 1 end)
    IO.inspect(Enum.map(stream, fn {:ok, v} -> v end))
  end
end

SweepAgents.main()
