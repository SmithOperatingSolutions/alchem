defmodule Main do
  # What a task that did not return ended with: what exit was given.
  def ended(t) do
    IO.inspect(Task.yield(t, 1000))
  end

  def told do
    receive do
      {:EXIT, _, why} -> IO.inspect(why != :normal)
    after
      500 -> IO.inspect(false)
    end
  end

  def main do
    Process.flag(:trap_exit, true)
    ended(Task.async(fn -> exit(:mine) end))
    ended(Task.async(fn -> exit("a text") end))
    ended(Task.async(fn -> exit("") end))
    ended(Task.async(fn -> exit(:shutdown) end))
    ended(Task.async(fn -> exit({:shutdown, :done}) end))
    ended(Task.async(fn -> exit(:noproc) end))
    ended(Task.async(fn -> exit(:"two words") end))
    for _ <- 1..7, do: told()
    # One that ends with a process it is linked to ends for its reason.
    t =
      Task.async(fn ->
        spawn_link(fn -> exit(:inner) end)
        Process.sleep(5000)
      end)

    IO.inspect(Task.yield(t, 2000))
    told()
    p = spawn(fn -> Process.sleep(5000) end)
    ref = Process.monitor(p)
    q = spawn(fn ->
      Process.link(p)
      exit(:both)
    end)

    receive do
      {:DOWN, ^ref, :process, _, why} -> IO.inspect({why, p == q})
    end
  end
end

Logger.configure(level: :none)
Main.main()
