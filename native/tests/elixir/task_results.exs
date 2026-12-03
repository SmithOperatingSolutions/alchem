defmodule Main do
  def main() do
    IO.inspect(Task.await(Task.completed(5)))
    quick = Task.async(fn -> 1 end)
    slow = Task.async(fn ->
      Process.sleep(1000)
      2
    end)
    Process.sleep(50)
    results = Task.yield_many([quick, slow], 100)
    IO.inspect(Enum.map(results, fn {_, result} -> result end))
    IO.inspect(Task.shutdown(slow))
    done = Task.async(fn -> :done end)
    Process.sleep(50)
    IO.inspect(Task.shutdown(done))
    IO.inspect(Task.yield(Task.async(fn -> 7 end)))
    later = Task.async(fn ->
      Process.sleep(200)
      :later
    end)
    IO.inspect(Task.ignore(later))
    finished = Task.async(fn -> 3 end)
    Process.sleep(50)
    IO.inspect(Task.ignore(finished))
    killed = Task.async(fn ->
      Process.sleep(1000)
      0
    end)
    IO.inspect(Task.shutdown(killed, :brutal_kill))
    IO.inspect(Task.shutdown(Task.async(fn -> 4 end) |> then(fn t ->
      Process.sleep(50)
      t
    end), 100))
  end
end

Main.main()
