defmodule Main do
  # link and unlink give true, whatever was linked before; linking to a
  # process that is over is an error, or a message where exits are trapped.
  def main do
    over = spawn(fn -> :ok end)
    Process.sleep(50)

    try do
      Process.link(over)
    rescue
      e -> IO.puts(Exception.message(e))
    end

    IO.inspect(Process.unlink(over))
    p = spawn(fn -> Process.sleep(1000) end)
    IO.inspect({Process.link(p), Process.link(p), Process.unlink(p), Process.unlink(p)})
    IO.inspect({Process.exit(over, :kill), Process.link(self())})
    ref = Process.monitor(p)
    IO.inspect({Process.demonitor(ref), Process.demonitor(ref)})
    Process.flag(:trap_exit, true)
    IO.inspect(Process.link(over))

    receive do
      {:EXIT, ^over, why} -> IO.inspect(why)
    end
  end
end

Main.main()
