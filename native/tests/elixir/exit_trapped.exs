defmodule Main do
  def main do
    parent = self()
    child = spawn(fn ->
      Process.flag(:trap_exit, true)
      send(parent, :ready)
      receive do
        {:EXIT, _from, reason} -> send(parent, {:trapped, reason})
      end
    end)
    receive do
      :ready -> :ok
    end
    Process.exit(child, :shutdown)
    receive do
      {:trapped, reason} -> IO.inspect(reason)
    after
      500 -> IO.puts("nothing")
    end
    other = spawn(fn -> Process.sleep(5000) end)
    Process.exit(other, :kill)
    Process.sleep(20)
    IO.inspect(Process.alive?(other))
    x = 1
    case x do
      1 -> :ok
      _ -> :error
    end
    if x == 1 do
      :fine
    end
    IO.puts("done")
  end
end

Main.main()
