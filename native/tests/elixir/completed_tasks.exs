defmodule Main do
  # A task that is over when it is made, and what is asked of a task.
  def part_1 do
    IO.inspect(Task.ignore(Task.completed(5)))
    IO.inspect(Task.shutdown(Task.completed(5)))
    IO.inspect(Task.shutdown(Task.completed(5), 0))
    IO.inspect(Task.shutdown(Task.completed(5), :brutal_kill))
    IO.inspect(Task.yield(Task.completed(5), 0))
    IO.inspect(Task.yield(Task.completed(5)))
    IO.inspect(Task.await(Task.completed(5), 0))
    IO.inspect(Task.await(Task.completed(5)))
    IO.inspect(Task.await_many([Task.completed(5), Task.completed(6)], 0))
    IO.inspect(Task.yield_many([Task.completed(5)], 0) |> Enum.map(fn {_, r} -> r end))
    t = Task.async(fn -> 7 end)
    Process.sleep(50)
    IO.inspect(Task.shutdown(t))
    t = Task.async(fn -> 7 end)
    Process.sleep(50)
    IO.inspect(Task.ignore(t))
    t = Task.async(fn -> Process.sleep(200) end)
    IO.inspect(Task.shutdown(t, 0))
    t = Task.async(fn -> Process.sleep(20) end)
    IO.inspect(Task.shutdown(t, 1000))
    t = Task.async(fn -> Process.sleep(200) end)
    IO.inspect(Task.yield(t, 10))
    t = Task.async(fn -> Process.sleep(200) end)
    IO.inspect(Task.ignore(t))
    t = Task.completed([1, 2])
    IO.inspect({Task.await(t), Task.yield(Task.completed("x"))})
    t = Task.completed(nil)
    IO.inspect(Task.yield(t))
  end

  def main do
    part_1()
  end
end

Main.main()
