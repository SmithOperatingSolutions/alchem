defmodule Main do
  def running(child) do
    case child do
      p when is_pid(p) -> true
      _ -> false
    end
  end

  def main do
    {:ok, sup} = Supervisor.start_link([{Agent, fn -> 5 end}, {Task, fn -> Process.sleep(100) end}], strategy: :one_for_one)
    IO.inspect(Enum.map(Supervisor.which_children(sup), fn {id, child, type, modules} -> {id, running(child), type, modules} end))
    IO.inspect(Supervisor.count_children(sup)[:specs])
    Process.sleep(200)
    IO.inspect(Enum.map(Supervisor.which_children(sup), fn {id, child, _, _} -> {id, running(child)} end))
    IO.inspect(Supervisor.count_children(sup)[:specs])
    IO.inspect(Supervisor.stop(sup))
    IO.inspect({Task.child_spec(fn -> 1 end).restart, Supervisor.child_spec(Agent.child_spec(fn -> 1 end), id: :other).id})
  end
end

Main.main()
