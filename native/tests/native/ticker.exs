defmodule Ticker do
  @on_load :load

  def load do
    NIF.load("./ticker")
  end

  @spec start(integer) :: reference()
  def start(_ticks), do: NIF.error(:nif_not_loaded)

  @spec drain(reference()) :: [integer]
  def drain(_signal), do: NIF.error(:nif_not_loaded)

  # Takes what the library's thread did until there are n of them, and
  # sends it to the process that asked, a value at a time.
  def relay(signal, to, n) do
    if n <= 0 do
      send(to, :done)
    else
      NIF.wait(signal)
      got = drain(signal)
      Enum.each(got, fn v -> send(to, {:tick, v}) end)
      relay(signal, to, n - length(got))
    end
  end
end

defmodule Main do
  def collect(sum, count) do
    receive do
      {:tick, v} -> collect(sum + v, count + 1)
      :done -> {sum, count}
    end
  end

  def main do
    signal = Ticker.start(50)
    me = self()
    spawn(fn -> Ticker.relay(signal, me, 50) end)
    spawn(fn -> Process.sleep(20); IO.puts("another process ran meanwhile") end)
    IO.inspect(collect(0, 0))
  end
end
