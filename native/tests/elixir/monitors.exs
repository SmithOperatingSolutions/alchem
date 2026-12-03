defmodule Monitors do
  def watch(pid) do
    ref = Process.monitor(pid)
    receive do
      {:DOWN, ^ref, :process, ^pid, reason} -> reason
    end
  end

  def main do
    IO.inspect(watch(spawn(fn -> :ok end)))
    IO.inspect(watch(spawn(fn -> exit(:boom) end)))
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
    send(self(), {:EXIT, 7})
    receive do
      m -> IO.inspect(m)
    end
  end
end

Monitors.main()
