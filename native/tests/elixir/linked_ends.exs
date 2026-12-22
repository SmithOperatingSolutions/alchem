defmodule Main do
  # A process that traps exits is told of the end of each one linked to it,
  # whoever ended it, and only once.
  def told do
    receive do
      {:EXIT, _, why} -> IO.inspect(why)
    after
      200 -> IO.puts("nothing")
    end
  end

  def waits do
    receive do
      :stop -> :ok
    end
  end

  def main do
    Process.flag(:trap_exit, true)
    # Ended by its own return.
    a = spawn_link(fn -> waits() end)
    send(a, :stop)
    told()
    told()
    # Linked after it started.
    b = spawn(fn -> waits() end)
    IO.inspect(Process.link(b))
    Process.exit(b, :shutdown)
    told()
    # Unlinked again.
    c = spawn_link(fn -> waits() end)
    Process.unlink(c)
    Process.exit(c, :shutdown)
    told()
    # Not linked.
    d = spawn(fn -> waits() end)
    Process.exit(d, :shutdown)
    told()
    # Stopped by another process.
    e = spawn_link(fn -> waits() end)
    spawn(fn -> Process.exit(e, :over) end)
    told()
    # Its own exit.
    spawn_link(fn -> exit(:mine) end)
    told()
    spawn_link(fn -> exit(:normal) end)
    told()
    # A process that was over when it was linked.
    f = spawn(fn -> :ok end)
    Process.sleep(50)
    Process.link(f)
    told()
    # A task that is awaited.
    t = Task.async(fn -> 5 end)
    IO.inspect(Task.await(t))
    told()
    u = Task.async(fn -> Process.sleep(5000) end)
    IO.inspect(Task.shutdown(u))
    told()
    IO.inspect(Process.flag(:trap_exit, false))
    g = spawn_link(fn -> waits() end)
    send(g, :stop)
    told()
  end
end

Main.main()
