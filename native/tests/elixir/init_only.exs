defmodule Idle do
  use GenServer
  def init(n) do
    IO.puts("init #{n}")
    {:ok, n}
  end
end

defmodule Main do
  def main do
    {:ok, pid} = GenServer.start_link(Idle, 1)
    IO.inspect(is_pid(pid))
    IO.inspect(GenServer.stop(pid))
    IO.puts("stopped")
  end
end

Main.main()
