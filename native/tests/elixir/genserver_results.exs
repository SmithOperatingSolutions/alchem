defmodule Clock do
  use GenServer

  def init(start) do
    if start < 0 do
      {:stop, "negative start"}
    else
      {:ok, start, 20}
    end
  end

  def handle_call(:read, _from, ticks), do: {:reply, ticks, ticks, :hibernate}
  def handle_call(:wait, _from, ticks), do: {:reply, ticks, ticks, 20}
  def handle_call(:quit, _from, ticks), do: {:stop, {:shutdown, :asked}, ticks, ticks}

  def handle_cast(:later, ticks), do: {:noreply, ticks, 20}
  def handle_cast(:stop, ticks), do: {:stop, "told to stop", ticks}

  def handle_info(:timeout, ticks) do
    IO.puts("timeout at #{ticks}")
    {:noreply, ticks + 1}
  end

  def terminate(reason, ticks) do
    IO.puts("terminate #{inspect(reason)} at #{ticks}")
    :ok
  end

  def main do
    # The error reports of a server that stops with another reason carry the
    # time, which differs on every run.
    Logger.configure(level: :none)
    {:ok, clock} = GenServer.start(Clock, 0, name: Clock)
    Process.sleep(100)
    IO.inspect(GenServer.call(clock, :read))
    case GenServer.start(Clock, 5, name: Clock) do
      {:error, {:already_started, found}} -> IO.puts("already started: #{found == clock}")
      other -> IO.inspect(other)
    end
    GenServer.cast(clock, :later)
    Process.sleep(100)
    IO.inspect(GenServer.call(clock, :wait))
    Process.sleep(100)
    IO.inspect(GenServer.call(clock, :quit))
    Process.sleep(20)
    case GenServer.whereis(Clock) do
      nil -> IO.puts("stopped")
      _ -> IO.puts("running")
    end
    IO.inspect(GenServer.start(Clock, -1))
    {:ok, other} = GenServer.start(Clock, 10)
    GenServer.cast(other, :stop)
    Process.sleep(50)
    {:ok, last} = GenServer.start(Clock, 7)
    GenServer.stop(last, :closing)
  end
end

Clock.main()
