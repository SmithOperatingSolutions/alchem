defmodule TrapExits do
  def main do
    IO.inspect(Process.flag(:trap_exit, true))
    boom = spawn_link(fn -> exit(:boom) end)
    receive do
      {:EXIT, ^boom, reason} -> IO.inspect({:boom, reason})
    end
    quiet = spawn_link(fn -> :ok end)
    receive do
      {:EXIT, ^quiet, reason} -> IO.inspect({:quiet, reason})
    end
    IO.inspect(Process.flag(:trap_exit, false))
    IO.puts("still here")
  end
end

TrapExits.main()
