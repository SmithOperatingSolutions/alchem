defmodule Notifier do
  def start do
    spawn(fn -> loop([]) end)
  end
  defp loop(seen) do
    receive do
      {:notify, msg} -> loop([msg | seen])
      {:history, from} ->
        send(from, {:history, Enum.reverse(seen)})
        loop(seen)
    end
  end
end

defmodule SweepNotifier do
  def main do
    pid = Notifier.start()
    send(pid, {:notify, "a"})
    send(pid, {:notify, "b"})
    send(pid, {:history, self()})
    receive do
      {:history, list} -> IO.inspect(list)
    end
  end
end

SweepNotifier.main()
