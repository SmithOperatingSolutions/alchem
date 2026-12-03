defmodule Monitors do
  def watch(pid) do
    ref = Process.monitor(pid)
    receive do
      {:DOWN, ^ref, :process, ^pid, reason} -> reason
    end
  end

  def main do
    IO.inspect(watch(spawn(fn -> Process.sleep(20) end)))
    IO.inspect(watch(spawn(fn ->
      Process.sleep(20)
      exit(:boom)
    end)))
    done = spawn(fn -> :ok end)
    Process.sleep(50)
    IO.inspect(watch(done))
    worker = spawn(fn ->
      receive do
        {:work, n} -> exit(if n > 1, do: :many, else: :one)
      end
    end)
    ref = Process.monitor(worker)
    send(worker, {:work, 2})
    receive do
      {:DOWN, ^ref, :process, _, why} -> IO.puts("worker ended: #{why}")
    end
    sleeper = spawn(fn -> Process.sleep(50) end)
    IO.inspect(Process.demonitor(Process.monitor(sleeper)))
    receive do
      {:DOWN, _, :process, _, _} -> IO.puts("a monitor let go still came")
    after
      200 -> IO.puts("no message of a monitor let go")
    end
    send(self(), {:EXIT, 7})
    receive do
      m -> IO.inspect(m)
    end
  end
end

Monitors.main()
