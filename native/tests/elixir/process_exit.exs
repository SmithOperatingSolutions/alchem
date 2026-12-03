defmodule ProcessExit do
  def wait() do
    Process.sleep(5000)
    1
  end

  def main do
    p = spawn(fn -> wait() end)
    IO.inspect(Process.exit(p, :normal))
    Process.sleep(20)
    IO.inspect(Process.alive?(p))
    IO.inspect(Process.exit(p, :shutdown))
    Process.sleep(20)
    IO.inspect(Process.alive?(p))
    q = spawn(fn -> wait() end)
    ref = Process.monitor(q)
    Process.exit(q, :kill)
    receive do
      {:DOWN, ^ref, :process, _, reason} -> IO.inspect(reason)
    end
  end
end

ProcessExit.main()
