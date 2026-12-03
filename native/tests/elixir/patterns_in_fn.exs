defmodule Main do

  def area(s) do
    case s do
      {:circle, r} -> 3 * r * r
      {:square, side} -> side * side
    end
  end

  def main() do
    tasks = [Task.async(fn -> 1 end), Task.async(fn -> 2 end)]
    IO.inspect(Enum.map(Task.yield_many(tasks, 1000), fn {_, {:ok, v}} -> v end))
    shapes = [{:circle, 1}, {:circle, 2}]
    IO.inspect(Enum.map(shapes, fn {:circle, r} -> r * 10 end))
    IO.inspect(Enum.map(shapes, &area/1))
    {:ok, tasks2} = Task.Supervisor.start_link(max_children: 1)
    {:ok, _} = Task.Supervisor.start_child(tasks2, fn -> Process.sleep(1000) end)
    refused = case Task.Supervisor.start_child(tasks2, fn -> 0 end) do
      {:ok, _} -> :started
      {:error, reason} when is_atom(reason) -> reason
      _ -> :other
    end
    IO.inspect(refused)
  end
end

Main.main()
