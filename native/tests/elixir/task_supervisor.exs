defmodule Main do
  def main() do
    {:ok, sup} = Task.Supervisor.start_link()
    task = Task.Supervisor.async(sup, fn -> 6 * 7 end)
    IO.inspect(Task.await(task))
    quiet = Task.Supervisor.async_nolink(sup, fn -> 1 end)
    IO.inspect(Task.yield(quiet, 1000))
    {:ok, sleeper} = Task.Supervisor.start_child(sup, fn -> Process.sleep(60000) end)
    IO.inspect(length(Task.Supervisor.children(sup)))
    IO.inspect(Task.Supervisor.children(sup) == [sleeper])
    IO.inspect(Task.Supervisor.terminate_child(sup, sleeper))
    IO.inspect(Task.Supervisor.terminate_child(sup, sleeper))
    IO.inspect(Task.Supervisor.children(sup))

    {:ok, _} = Task.Supervisor.start_link(name: Tasks, max_children: 1)
    IO.inspect(Task.await(Task.Supervisor.async(Tasks, fn -> :named end)))
    {:ok, _} = Task.Supervisor.start_child(Tasks, fn -> Process.sleep(60000) end)
    IO.inspect(Task.Supervisor.start_child(Tasks, fn -> 1 end))
    IO.inspect(length(Task.Supervisor.children(Tasks)))

    children = [{Task.Supervisor, name: Workers}]
    {:ok, _} = Supervisor.start_link(children, strategy: :one_for_one)
    IO.inspect(Task.await(Task.Supervisor.async(Workers, fn -> "under a supervisor" end)))
  end
end

Main.main()
