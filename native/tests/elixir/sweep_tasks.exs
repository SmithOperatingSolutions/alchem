defmodule Tasks do
  def slow_square(n) do
    Process.sleep(10)
    n * n
  end
end

defmodule SweepTasks do
  def main do
    tasks = Enum.map(1..4, fn n -> Task.async(fn -> Tasks.slow_square(n) end) end)
    IO.inspect(Task.await_many(tasks))
    results = 1..4 |> Task.async_stream(&Tasks.slow_square/1) |> Enum.map(fn {:ok, v} -> v end)
    IO.inspect(results)
    t = Task.async(fn -> :done end)
    IO.inspect(Task.await(t))
    {:ok, agent} = Agent.start_link(fn -> [] end)
    Enum.each(1..3, fn i -> Agent.update(agent, &[i | &1]) end)
    IO.inspect(Agent.get(agent, &Enum.reverse/1))
  end
end

SweepTasks.main()
