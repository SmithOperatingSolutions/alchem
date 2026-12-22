defmodule Clock do
  use GenServer

  def init(n), do: {:ok, n}

  # A timer that is stopped says how long it had left, and false once it is
  # over.
  def handle_call(:left, _from, n) do
    t = Process.send_after(self(), :tick, 5000)
    left = Process.read_timer(t)
    IO.inspect({is_integer(left), left > 4000, left <= 5000})
    stopped = Process.cancel_timer(t)
    IO.inspect({is_integer(stopped), stopped > 4000, stopped <= 5000})
    IO.inspect({Process.cancel_timer(t), Process.read_timer(t)})
    IO.inspect(Process.cancel_timer(t) == false)
    {:reply, :ok, n}
  end

  def handle_call(:asked, _from, n) do
    t = Process.send_after(self(), :tick, 5000)
    IO.puts(if Process.cancel_timer(t), do: "stopped", else: "over")
    IO.puts(if Process.cancel_timer(t), do: "stopped", else: "over")
    again = Process.send_after(self(), :tick, 5000)

    case Process.cancel_timer(again) do
      false -> IO.puts("over")
      ms -> IO.inspect(is_integer(ms))
    end

    {:reply, :ok, n}
  end

  def handle_info(:tick, n) do
    IO.puts("a tick")
    {:noreply, n + 1}
  end
end

defmodule Main do
  def main do
    {:ok, clock} = GenServer.start_link(Clock, 0)
    GenServer.call(clock, :left)
    GenServer.call(clock, :asked)
    IO.puts("done")
  end
end

Main.main()
